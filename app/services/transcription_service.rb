# frozen_string_literal: true

class TranscriptionService
  include ServiceObject
  YTDL_ROOT = "#{Rails.root}/scripts/ytdl-mp3"
  SAFE_STRING_REGEX = /[^a-zA-Z0-9] /
  MAX_TRIES = 10
  # "live" is a band, but we have to ignore it, sorry Live
  IGNORE_WORDS = %w[karaoke cover live]

  def initialize(options = {})
    @options = {
      name: nil,
      artist_name: nil,
      is_pretranscribed: false,
      lines_identifier: nil,
      path_to_mp3: "#{YTDL_ROOT}/download.mp3",
      # library_pattern example -> "/Volumes/Data/media/music/**/*.mp3"
      library_pattern: nil,
      user_id: User.where(is_admin: true).first.id
    }.merge(options)

    @results_cursor = 0
    @youtube_url = nil
  end

  def call
    begin
      logger.info "TranscriptionService called with options: #{@options.inspect}"
      if @options[:is_pretranscribed]
        raise NotImplementedError, "TODO - skip_transcription"
      elsif @options[:library_pattern]
        raise NotImplementedError, "TODO - transcribe_library"
      else
        logger.info "Transcription is required"
        process
      end

      reply(payload: {})
    rescue => e
      logger.info "Error: #{e.message}"
      reply(error: e)
    end
  end

  def process
    @youtube_url = ""

    loop do
      @youtube_url = find_youtube_url(
        @options[:name], @options[:artist_name]
      )
      logger.info(
        "Try ##{@results_cursor+1} of #{@youtube_url}"
      )
      @results_cursor += 1
      break if download_from_youtube(@youtube_url)

      if @results_cursor >= MAX_TRIES
        raise StandardError,
          "Exhausted all tries for #{@options[:name]} " \
          "- #{@options[:artist_name]}"
      end
      sleep(1)
    end

    logger.info "ID3 tag found for " \
      "#{@youtube_url}... transcribing."
    transcribe(
      @options[:path_to_mp3], @youtube_url.parameterize
    )
    post_from_local(
      @options[:path_to_mp3],
        user_id: @options[:user_id],
        lines_identifier: @youtube_url.parameterize,
        name: @options[:name],
        artist_name: @options[:artist_name]
    )
  end

  def find_youtube_url(name, artist_name)
    # only search if we don't have a result set already
    unless @results
      videos = Yt::Collections::Videos.new
      safe_artist_name = make_safe_string(artist_name)
      safe_name = make_safe_string(name)
      query = "#{safe_artist_name} #{safe_name}"
      raw_results = videos.
        where(
          q: "allintitle: #{query}, -cover, " \
            "-karaoke, -live, -mashup",
          safe_search: "none"
        ).
        first(30)
      @results = raw_results.
        select { make_safe_string(_1.snippet.data["title"]).include? safe_name.downcase }.
        select { make_safe_string(_1.snippet.data["title"]).include? safe_artist_name.downcase }.
        sort_by { |video| video.snippet.data["title"].length }.
        first(10)
    end
    # This
    # if (video = @results[@results_cursor])

    if (video = @results.sample)
      logger.info "Trying video: " \
        "#{video.snippet.data["title"]}, id: #{video.id}"
      @results_cursor += 1
      # return the youtube URL for the video
      return "https://www.youtube.com/watch?v=#{video.id}"
    end

    raise StandardError,
      "No video was found for #{query}"
  end

  def download_from_youtube(url)
    system("rm -f #{YTDL_ROOT}/*.mp3")
    logger.info "Downloading #{url}"
    command = "ytdl-mp3 -v -n -o #{YTDL_ROOT} '#{url}'"
    Open3.popen3(command) do |stdin, stdout, stderr, wait_thr|
      logger.info(stdout.read)
      # # Read error messages from command's standard error
      logger.info(stderr.read)
      # exit_status = wait_thr.value

      return false unless wait_thr.value&.success?
    end
    system("mv #{YTDL_ROOT}/*.mp3 #{@options[:path_to_mp3]}")
    filesize = File.size(@options[:path_to_mp3]).to_f / 2**20

    (filesize > 1.0 || filesize < 10.0)
  end

  # Loads given path_to_mp3 with whisper.cpp, transcribes it
  # and saves to ./tmp/words in the Rails Root.
  #
  # @param path_to_mp3 - full path to mp3 file to transcribe.
  # @param id - for saving the tmp json / so we don't mix-match
  #
  def transcribe(path_to_mp3, id = "words")
    logger.info "Transcribing #{path_to_mp3} with whisper.cpp"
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
  def post_from_local(path_to_mp3, options = {})
    logger.info "Posting from local #{path_to_mp3}"
    options = {
      user_id: 1,
      lines_identifier: "words",
      is_pretranscribed: true,
      name: @options[:name],
      artist_name: @options[:artist_name]
    }.merge(options)

    if handle_id3_tags
      song_identifier = "#{@pretty_artist_name} - #{@pretty_name}"
      return if is_already_generated(song_identifier)

      logger.info "Posting from local #{song_identifier}"
      artist_response = send_post_request(
        "#{Rails.configuration.global.remote_host}" \
          "/artists/generate",
        { artist: { name: @pretty_artist_name } }.to_json
      )
      unless artist_id = JSON.parse(artist_response.body)["id"]
        logger.info "Something went wrong creating #{song_identifier}"
        return
      end
      path_prefix = "#{Rails.root}"
      song_response = send_get_request(
        "#{Rails.configuration.global.remote_host}" \
          "/songs/exist", { song: {
          artist_id: artist_id,
          name: @pretty_name
        }
      }.to_json)

      if song_response.code == "200"
        raise StandardError, "#{song_identifier} already exists"
      end

      unless options[:is_pretranscribed]
        logger.info "Transcribing #{@pretty_artist_name} - #{@pretty_name}"
        transcribe(path_to_mp3)
      end

      output = JSON.load(File.open(
        "#{path_prefix}/tmp/#{options[:lines_identifier]}.json"
      ))
      song_response = send_post_request(
        "#{Rails.configuration.global.remote_host}" \
          "/songs/generate", { song: {
          artist_id: artist_id,
          name: @pretty_name,
          lines_attributes: output["transcription"].
            map { {
              content: _1["text"].strip,
              user_id: User.where(is_admin: true).first.id
            }
          }
        }
      }.to_json)
    else
      logger.info "Artist / name not computed for #{path_to_mp3}"
      raise StandardError, "ID3 tags not found for #{path_to_mp3}"
    end
  end

  # Iterates over the files matching :pattern and creates
  # the data on the remote system.
  #
  def transcribe_library(pattern = "/Volumes/Data/media/music/**/*.mp3")
    songs = Dir.glob(pattern)
    songs.each_with_index do |mp3_path, i|
      logger.info "\nProcessing #{mp3_path} (#{i + 1}/#{songs.count})"
      post_from_local(mp3_path, is_pretranscribed: false)
    rescue StandardError => e
      note_generation(e.message)
      next
    end
  end

  # Keeps track locally of files that have been processes
  # to prevent duplication / same cpu cycles.
  #
  def note_generation(song_identifier)
    File.open(Rails.root.join("generated.txt"), "a") do |file|
      file.write(song_identifier + "\n")
    end
  end

  def is_already_generated(song_identifier)
    # TODO need to check DB for searches
    return false unless @lines_identifier == "words"

    File.open(Rails.root.join("generated.txt"), "r") do |file|
      file.each_line do |line|
        if line.include?(song_identifier)
          logger.info "#{@pretty_artist_name}" \
            "- #{@pretty_name} already generated."
          return true
        end
      end
    end
    false
  end

  def handle_id3_tags
    mp3_file = File.open(@options[:path_to_mp3], "rb")
    @id3_tag = ::ID3Tag.read(mp3_file)

    if (
      @id3_tag&.title.present? &&
      @id3_tag.artist.present? &&
      (
        make_safe_string(@id3_tag.title).
          include?(make_safe_string(@options[:name])) &&
        make_safe_string(@id3_tag.artist).
          include?(make_safe_string(@options[:artist_name]))
      )
    )
      logger.info "ID3 title: #{@id3_tag.title}"
      logger.info "ID3 artist: #{@id3_tag.artist}"
      logger.info "Given Song Name: #{@options[:name]}"
      logger.info "Given Artist Name: #{@options[:artist_name]}"

      @pretty_artist_name = @id3_tag.artist
      @pretty_name = @id3_tag.title
    else
      @pretty_artist_name =
        make_safe_string(@options[:artist_name]).humanize
      @pretty_name =
        make_safe_string(@options[:name]).humanize
    end
    logger.info "Using pretty names for song and artist"
    logger.info "Pretty artist name: #{@pretty_artist_name}"
    logger.info "Pretty song name: #{@pretty_name}"
    true
  end

private

  def make_safe_string(string)
    string.gsub(SAFE_STRING_REGEX, "").downcase
  end

  def send_post_request(url, body)
    uri = URI(url)
    conn = Net::HTTP.new(uri.host, uri.port)
    conn.read_timeout = 999999
    conn.use_ssl = true if uri.instance_of?(URI::HTTPS)
    req = Net::HTTP::Post.new(uri.request_uri)
    req.body = body
    req.content_type = "application/json"

    conn.request(req)
  end

  def send_get_request(url, body)
    uri = URI(url)
    conn = Net::HTTP.new(uri.host, uri.port)
    conn.read_timeout = 999999
    conn.use_ssl = true if uri.instance_of?(URI::HTTPS)
    req = Net::HTTP::Get.new(uri.request_uri)
    req.body = body
    req.content_type = "application/json"

    conn.request(req)
  end
end
