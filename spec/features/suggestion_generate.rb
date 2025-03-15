require 'rails_helper'

feature 'Suggestion->generate' do
  include ActiveJob::TestHelper

  let!(:user) { create(:admin_user) }

  it 'searches, downloads, transcribes and posts', js: true do
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    _stub_get_from_youtube
    _stub_post_to_wordstothesong

    login(user)
    visit songs_path

    within("#song_search") do
      fill_in "search_name_or_artist_name_cont",
        with: "somethingweaintgot"
      click_button "Search"
    end

    page.find("#search-no-results")
    click_link "Suggest"

    within("#suggest-a-song") do
      fill_in "suggestion_song_name", with: "linoleum"
      fill_in "suggestion_artist_name", with: "nofx"

      click_button "Let it be known"
    end

    page.find(".c-flash--notice", text: "Suggestion received")
    puts ''

    # perform_enqueued_jobs
    perform_enqueued_jobs do
      SearchAndGenerateJob.perform_later(Suggestion.last)
    end

    expect(page).to have_selector(
      ".c-flash--notice",
      text: "Suggestion received"
    )
  end

private

  def _stub_get_from_youtube
    # From lib/yt/request.rb -> parse_response!
    stub_request(
      :get,
      "https://www.googleapis.com/youtube/v3/search?key=REDACTED-YOUTUBE-API-KEY&maxResults=50&order=date&part=snippet&q=nofx%20linoleum%20music%20video%20-karaoke%20-live%20-cover%20%7C%20nofx%20linoleum%20official%20-karaoke%20-live%20-cover%20%7Cnofx%20linoleum%20-karaoke%20-live%20-cover&safeSearch=none&type=video"
    ).
      with(
        headers: {
          'Content-Length'=>'0',
          'User-Agent'=>'Yt::Request (gzip)'
        }).
      to_return(
        status: 200,
        body: File.read(Rails.root.join(
          "spec", "mocks", "youtube-search-nofx-linoleum.json"
        )),
        headers: {}
      )
  end

  def _stub_post_to_wordstothesong
    stub_request(
      :post, "https://wordstothesong.com/artists/generate"
    ).
      with(body: { artist: { name: "Artist Name" } }.to_json).
      to_return(
        status: 200,
        body: { id: 1, message: "found" }.to_json
      )
  end
end
