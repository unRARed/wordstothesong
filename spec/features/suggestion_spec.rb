require 'rails_helper'

RSpec.feature "Suggestions", type: :feature do
  let!(:user) { create(:user) }

  it "creates a new :generate kind of suggestion" do
    login(user)

    visit generate_suggestions_path

    within "#suggest-a-song form" do
      fill_in "suggestion_song_name", with: "Song Name"
      fill_in "suggestion_artist_name", with: "Artist Name"
      click_button "Let it be"
    end

    expect(page).to have_text("Suggestion received")
  end
end
