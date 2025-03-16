# frozen_string_literal: true

class TranscriptionService
  include ServiceObject
  YTDL_ROOT = "#{Rails.root}/scripts/ytdl-mp3"
  SAFE_STRING_REGEX = /[^a-zA-Z0-9] /
  MAX_TRIES = 10
  IGNORE_WORDS = %w[karaoke live cover]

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
        raise StandardError, "Exhausted all tries for #{@options[:name]} " \
          "- #{@options[:artist_name]}"
      end
      sleep(1)
    end

    if (id3_tag = fetch_id3_tags(@options[:path_to_mp3]))
      logger.info "ID3 tag found for #{@youtube_url}... transcribing."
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
    else
      @results_cursor += 1
      process
    end
  end

  def find_youtube_url(name, artist_name)
    # only search if we don't have a result set already
    unless @results
      videos = Yt::Collections::Videos.new
      safe_artist_name = artist_name.gsub(SAFE_STRING_REGEX, "")
      safe_name = name.gsub(SAFE_STRING_REGEX, "")
      query = "#{safe_artist_name} #{safe_name}"
      @results = videos.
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
    end
    if (video = @results[@results_cursor])
      return "https://youtu.be/#{video.id}"
    end

    raise StandardError,
      "No video was found for #{query}"
  end

  def download_from_youtube(url)
    logger.info "Downloading #{url}"
    # Remove any orphaned mp3s first
    system("rm #{YTDL_ROOT}/*.mp3")
    command = "ytdl-mp3 -o #{YTDL_ROOT} '#{url}'"
    Open3.popen3(command) do |stdin, stdout, stderr, wait_thr|
      logger.info(stdout.read)
      # # Read error messages from command's standard error
      logger.info(stderr.read)
      # exit_status = wait_thr.value

      return false unless wait_thr.value&.success?
    end
    system("mv #{YTDL_ROOT}/*.mp3 #{@options[:path_to_mp3]}")
    true
  end

  # Loads given path_to_mp3 with whisper.cpp, transcribes it
  # and saves to ./tmp/words in the Rails Root.
  #
  # @param path_to_mp3 - full path to mp3 file to transcribe.
  # @param id - for saving the tmp json / so we don't mix-match
  #
  def transcribe(id = "words")
    logger.info "Transcribing #{@options[:path_to_mp3]} with whisper.cpp"
    system(
      "cd #{Rails.root}/scripts/whisper.cpp && " \
        "./build/bin/whisper-cli " \
        "-m models/ggml-medium.en.bin " \
        "-l english --suppress-nst " \
        "--no-prints " \
        "--output-json " \
        "-f \"#{@options[:path_to_mp3]}\" " \
        "--output-file #{Rails.root}/tmp/#{id}"
    )
  end

  def fetch_id3_tags(path_to_mp3)
    mp3_file = File.open(@options[:path_to_mp3], "rb")
    @id3_tag = ::ID3Tag.read(mp3_file)

    unless (
      @id3_tag.title.downcase.include?(@options[:name].downcase) &&
      @id3_tag.artist.downcase.include?(@options[:artist_name].downcase) &&
      IGNORE_WORDS.none? { |word| @id3_tag.title.downcase.include?(word) }
    )
      logger.info "ID3 tag does not match the provided name and artist"
      return nil
    end
    logger.info "#{@id3_tag.artist} matches #{@options[:artist_name]} and " \
      "#{@id3_tag.title} matches #{@options[:name]}"
    @id3_tag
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
    logger.info "Posting from local #{@options[:path_to_mp3]}"
    options = {
      user_id: 1,
      lines_identifier: "words",
      is_pretranscribed: true,
      name: @options[:name],
      artist_name: @options[:artist_name],
    }.merge(options)

    song_identifier = "#{tag.artist} - #{tag.title}"
    return if is_already_generated(song_identifier)

    artist_response = send_post_request(
      "#{Rails.configuration.global.remote_host}" \
        "/artists/generate",
      { artist: { name: tag.artist } }.to_json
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
        name: tag.title
      }
    }.to_json)

    if song_response.code == "200"
      raise StandardError, "#{song_identifier} already exists"
    end

    unless options[:is_pretranscribed]
      logger.info "Transcribing #{tag.artist} - #{tag.title}"
      transcribe(@options[:path_to_mp3])
    end

    output = JSON.load(File.open(
      "#{path_prefix}/tmp/#{options[:lines_identifier]}.json"
    ))
    song_response = send_post_request(
      "#{Rails.configuration.global.remote_host}" \
        "/songs/generate", { song: {
        artist_id: artist_id,
        name: tag.title,
        lines_attributes: output["transcription"].
          map { {
            content: _1["text"].strip,
            user_id: User.where(is_admin: true).first.id
          }
        }
      }
    }.to_json)
  end

  # Iterates over the files matching :pattern and creates
  # the data on the remote system.
  #
  def transcribe_library(pattern = "/Volumes/Data/media/music/**/*.mp3")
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
  def note_generation(song_identifier)
    File.open(Rails.root.join("generated.txt"), "a") do |file|
      file.write(song_identifier + "\n")
    end
  end

  def is_already_generated(song_identifier)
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

private

  def send_post_request(url, body)
    uri = URI(url)
    conn = Net::HTTP.new(uri.host, uri.port)
    conn.use_ssl = true if uri.instance_of?(URI::HTTPS)
    req = Net::HTTP::Post.new(uri.request_uri)
    req.body = body
    req.content_type = "application/json"

    conn.request(req)
  end

  def send_get_request(url, body)
    uri = URI(url)
    conn = Net::HTTP.new(uri.host, uri.port)
    conn.use_ssl = true if uri.instance_of?(URI::HTTPS)
    req = Net::HTTP::Get.new(uri.request_uri)
    req.body = body
    req.content_type = "application/json"

    conn.request(req)
  end
end
