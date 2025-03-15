require "id3tag"

# == Schema Information
#
# Table name: songs
#
#  artist_id  :integer          not null
#  created_at :datetime         not null
#  ended_at   :datetime
#  id         :integer          not null, primary key
#  name       :string           not null
#  paused_at  :datetime
#  slug       :string
#  started_at :datetime
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_songs_on_artist_id  (artist_id)
#  index_songs_on_slug       (slug) UNIQUE
#  index_songs_on_user_id    (user_id)
#

class Song < ApplicationRecord
  #REMOTE_HOST = "http://localhost:3000"
  REMOTE_HOST = "https://wordstothesong.com"
  YTDL_ROOT = "#{Rails.root}/scripts/ytdl-mp3"
  belongs_to :user
  belongs_to :artist

  delegate :name, to: :artist, prefix: true

  has_many :suggestions
  has_many :lines, dependent: :destroy
  has_many :turns, through: :suggestions

  validates :slug, presence: true, uniqueness: true

  before_validation :set_slug

  accepts_nested_attributes_for :lines

  scope :truncated, -> { limit(1000) }

  def self.ransackable_attributes(auth_object = nil) = [ "name" ]

  def self.ransackable_associations(auth_object = nil) = [ "artist", "lines" ]

  def self.find_youtube_url(name, artist_name, index = 0)
    videos = Yt::Collections::Videos.new
    safe_artist_name = artist_name.gsub(/[^a-zA-Z0-9] /, "")
    safe_name = name.gsub(/[^a-zA-Z0-9] /, "")
    query = "#{safe_artist_name} #{safe_name}"
    results = videos.
      where(
        q: "#{query} music video -karaoke -live -cover | " \
          "#{query} official -karaoke -live -cover |" \
          "#{query} -karaoke -live -cover",
        safe_search: "none"
      ).
      first(50).
      # limit to only results that are direct hits
      select { _1.snippet.data["title"].downcase.include? safe_name.downcase }.
      select { _1.snippet.data["title"].downcase.include? safe_artist_name.downcase }
    if (video = results[index])
      return "https://youtu.be/#{video.id}"
    end

    raise StandardError,
      "No video was found for #{query}"
  end

  def self.download_from_youtube(url)
    logger.info "Downloading #{url}"
    # Remove any orphaned mp3s first
    system("rm #{YTDL_ROOT}/*.mp3")
    command = "ytdl-mp3 -o #{YTDL_ROOT} '#{url}'"
    Open3.popen3(command) do |stdin, stdout, stderr, wait_thr|
      puts(stdout.read)
      # # Read error messages from command's standard error
      puts(stderr.read)
      # exit_status = wait_thr.value

      return false unless wait_thr.value&.success?
    end
    system("mv #{YTDL_ROOT}/*.mp3 #{YTDL_ROOT}/download.mp3")
    true
  end

  # Loads given path_to_mp3 with whisper.cpp, transcribes it
  # and saves to ./tmp/words in the Rails Root.
  #
  # @param path_to_mp3 - full path to mp3 file to transcribe.
  # @param id - for saving the tmp json / so we don't mix-match
  #
  def self.transcribe(path_to_mp3, id = "words")
    system(
      "cd #{Rails.root}/scripts/whisper.cpp && " \
        "./build/bin/whisper-cli " \
        "-m models/ggml-medium.en.bin " \
        "-l english --suppress-nst " \
        "--no-prints " \
        "--output-json " \
        "-f \"#{path_to_mp3}\" " \
        "--output-file #{Rails.root}/tmp/#{id}"
    )
  end

  # The compiled process of converting a name
  # and artist into transcribed lyrics.
  #
  # @param :params - the Rails params object from the Controller
  #
  def self.generate_from_local(params)
    tries = 0
    video_url = ""

    loop do
      video_url = Song.find_youtube_url(
        params[:name], params[:artist_name], tries
      )
      break if Song.download_from_youtube(video_url)

      tries += 1
      raise StandardError, "Failed to download video" if tries > 2
      logger.info "Try ##{tries+1} of #{video_url}"
      sleep(1)
    end

    Song.transcribe("#{YTDL_ROOT}/download.mp3", video_url.parameterize)
    Song.post_from_local(
      "#{YTDL_ROOT}/download.mp3",
      user_id: params[:user_id],
      lines_identifier: video_url.parameterize,
      name: params[:name],
      artist_name: params[:artist_name]
    )
  end

  # Given a path_to_mp3 and various :options, posts data to
  # the Words to the Song API endpoints for finding or creating
  # an Artist, Song and lines to it.
  #
  # @param path_to_mp3 - that path the file to provide the ID3 tagging.
  # @param options
  #   -> user_id - the ID on the remote system to associate to the data
  #   -> lines_identifier - the file name of the JSON file containing lyrics
  #   -> is_pretranscribed - whether we still need to transcribe or not
  #
  def self.post_from_local(path_to_mp3, options = {})
    options = {
      user_id: 1,
      lines_identifier: "words",
      is_pretranscribed: true,
      name: nil,
      artist_name: nil
    }.merge(options)
    mp3_file = File.open(path_to_mp3, "rb")
    tag = ::ID3Tag.read(mp3_file)
    byebug
    song_identifier = "#{tag.artist} - #{tag.title}"
    return if is_already_generated(song_identifier)

    artist_response = send_post_request(
      "#{REMOTE_HOST}/artists/generate",
      { artist: { name: tag.artist } }.to_json
    )
    unless artist_id = JSON.parse(artist_response.body)["id"]
      logger.info "Something went wrong creating #{song_identifier}"
      return
    end
    path_prefix = "#{Rails.root}"
    song_response = send_get_request(
      "#{REMOTE_HOST}/songs/exist", { song: {
        artist_id: artist_id,
        name: tag.title
      }
    }.to_json)

    if song_response.code == "200"
      raise StandardError, "#{song_identifier} already exists"
    end

    unless options[:is_pretranscribed]
      logger.info "Transcribing #{tag.artist} - #{tag.title}"
      Song.transcribe(path_to_mp3)
    end

    output = JSON.load(
      File.open("#{path_prefix}/tmp/#{options[:lines_identifier]}.json")
    )
    song_response = send_post_request(
      "#{REMOTE_HOST}/songs/generate", { song: {
        artist_id: artist_id,
        name: tag.title,
        lines_attributes: output["transcription"].
          map { {
            content: _1["text"].strip,
            user_id: User.first.id
          }
        }
      }
    }.to_json)
  end

  # Iterates over the files matching :pattern and creates
  # the data on the remote system.
  #
  def self.transcribe_library(pattern = "/Volumes/Data/media/music/**/*.mp3")
    songs = Dir.glob(pattern)
    songs.each_with_index do |path_to_mp3, i|
      logger.info "\nProcessing #{path_to_mp3} (#{i + 1}/#{songs.count})"
      post_from_local(
        path_to_mp3,
        is_pretranscribed: false
      )
    rescue StandardError => e
      note_generation(e.message)
      next
    end
  end

  # Keeps track locally of files that have been processes
  # to prevent duplication / same cpu cycles.
  #
  def self.note_generation(song_identifier)
    File.open(Rails.root.join("generated.txt"), "a") do |file|
      file.write(song_identifier + "\n")
    end
  end

  def self.is_already_generated(song_identifier)
    File.open(Rails.root.join("generated.txt"), "r") do |file|
      file.each_line do |line|
        if line.include?(song_identifier)
          logger.info "#{tag.artist} - #{tag.title} already generated."
          return true
        end
      end
    end
    false
  end

  def to_meta_tags
    {
      title: full_name
      # description: TODO
    }
  end

  def full_name
    "#{artist_name} - #{name}"
  end

  def suggestion_for(user)
    suggestions.find_by(user: user)
  end

  def info
    {
      suggestion_count: suggestions.count,
      player_up: turns.last ?
        turns.last.user.email_address :
        "Not started",
    }
  end

  def start
    if suggestions.count < 2
      raise StandardError.
        new("Song must have at least 2 players.")
    end
    update!(started_at: Time.current)
    suggestions.sample.turns.create!
  end

  def is_started? = started_at.present?
  def to_param = slug

  def self.send_post_request(url, body)
    uri = URI(url)
    conn = Net::HTTP.new(uri.host, uri.port)
    conn.use_ssl = true if uri.instance_of?(URI::HTTPS)
    req = Net::HTTP::Post.new(uri.request_uri)
    req.body = body
    req.content_type = "application/json"

    conn.request(req)
  end

  def self.send_get_request(url, body)
    uri = URI(url)
    conn = Net::HTTP.new(uri.host, uri.port)
    conn.use_ssl = true if uri.instance_of?(URI::HTTPS)
    req = Net::HTTP::Get.new(uri.request_uri)
    req.body = body
    req.content_type = "application/json"

    conn.request(req)
  end

  rails_admin do
    list do
      field :artist do
        column_width 300
      end
      field :name
    end

    edit do
      field :name do
        required true
      end
      field :artist do
        required true
      end
      field :user do
        required true
      end
    end
  end

private

  def set_slug
    return if persisted?

    self.slug = 12.times.map { ("a".."z").to_a.sample }.join
    self.slug = "#{artist_name.parameterize}-" \
      "#{name.parameterize}-#{self.slug}".downcase
  end
end
