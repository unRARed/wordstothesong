require 'rails_helper'

feature 'Suggestion->generate' do
  include ActiveJob::TestHelper

  let!(:user) { create(:admin_user) }

  before do
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    _stub_post_to_wordstothesong
  end

  it 'searches, downloads, transcribes and posts', js: true do
    _stub_youtube_with(
      "youtube-search-blink182-happyholidays",
      artist_name: "blink 182", name: "happy holidays"
    )

    suggestion_count = Suggestion.count
    song_count = Song.count
    artist_count = Artist.count
    line_count = Line.count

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
      fill_in "suggestion_song_name",
        with: "happy holidays you bastard"
      fill_in "suggestion_artist_name", with: "blink 182"

      click_button "Let it be known"
    end

    page.find(".c-flash--notice", text: "Suggestion received")

    perform_enqueued_jobs do
      SearchAndGenerateJob.perform_later(
        Suggestion.last
      )
    end

    expect(page).to have_selector(
      ".c-flash--notice",
      text: "Suggestion received"
    )
    expect(Suggestion.count).to eq(suggestion_count + 1)
    expect(Song.count).to eq(song_count + 1)
    expect(Artist.count).to eq(artist_count + 1)
    expect(Line.count).to be > line_count
  end

private

  def _stub_youtube_with(file_id, query)
    safe_artist_name = query[:artist_name].gsub(" ", "%20")
    safe_name = query[:name].gsub(" ", "%20")
    stub_request(
      :get,
      /.*googleapis.com\/youtube\/v3\/search.*q=.*#{safe_artist_name}.*#{safe_name}.*/
    ).
      with(
        headers: {
          'Content-Length'=>'0',
          'User-Agent'=>'Yt::Request (gzip)'
        }).
      to_return(
        status: 200,
        body: File.read(Rails.root.join(
          "spec", "mocks", "#{file_id}.json"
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
