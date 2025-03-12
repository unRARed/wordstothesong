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
  belongs_to :user
  belongs_to :artist

  delegate :name, to: :artist, prefix: true

  has_many :suggestions
  has_many :lines
  has_many :turns,
    through: :suggestions

  validates :slug, presence: true, uniqueness: true

  before_validation :set_slug

  accepts_nested_attributes_for :lines
  def self.ransackable_attributes(auth_object = nil)
    [ "name" ]
  end
  def self.ransackable_associations(auth_object = nil)
    [ "artist", "lines" ]
  end

  def self.transcribe_mp3s
    songs = Dir.glob("/Volumes/Data/media/music/**/*.mp3")
    songs.each do |path_to_mp3|
      mp3_file = File.open(path_to_mp3, "rb")
      tag = ID3Tag.read(mp3_file)
      song_identifier = "#{tag.artist} - #{tag.title}"
      next if check_generation(song_identifier)

      artist_response = send_post_request(
        "#{REMOTE_HOST}/artists/generate",
        { artist: { name: tag.artist } }.to_json
      )
      unless artist_id = JSON.parse(artist_response.body)["id"]
        puts "Something went wrong creating #{song_identifier}"
        next
      end
      path_prefix = "#{Rails.root}"
      song_response = send_get_request(
        "#{REMOTE_HOST}/songs/exist", { song: {
          artist_id: artist_id,
          name: tag.title
        }
      }.to_json)
      if song_response.code == "200"
        puts "#{song_identifier} already exists"
        note_generation(song_identifier)
        next
      end
      puts "Transcribing #{tag.artist} - #{tag.title}"
      system(
        "cd #{path_prefix}/scripts/whisper.cpp && " \
          "./build/bin/whisper-cli " \
          "-m models/ggml-medium.bin " \
          "-l english --suppress-nst " \
          "--no-prints " \
          "--output-json " \
          "-f \"#{path_to_mp3}\" " \
          "--output-file #{path_prefix}/tmp/words"
      )
      output = JSON.load(
        File.open("#{path_prefix}/tmp/words.json")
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
      song_response
    end
  end

  def self.note_generation(song_name)
    File.open(Rails.root.join("generated.txt"), "a") do |file|
      file.write(song_name + "\n")
    end
  end

  def self.check_generation(song_name)
    File.open(Rails.root.join("generated.txt"), "r") do |file|
      file.each_line do |line|
        return true if line.include?(song_name)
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
