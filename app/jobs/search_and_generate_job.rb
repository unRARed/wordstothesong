class SearchAndGenerateJob < ApplicationJob
  queue_as :default

  def perform(song)
    url = "#{Rails.configuration.global.remote_host}" \
      "/songs/search_and_generate"

    encoded_url = CGI.escape_html(url)
    uri = URI.parse(encoded_url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true if uri.instance_of? URI::HTTPS
    request = Net::HTTP::Post.new(uri.request_uri)
    request.body = {
      artist_name: song.artist_name,
      name: song.song_name,
      user_id: song.user_id
    }.to_json
    request["Content-Type"] = "application/json"
    http.request(request)
    # Do something later
  end
end
