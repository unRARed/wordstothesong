require 'rails_helper'

feature 'Song' do
  let(:user) { create(:user) }

  it 'setup' do
    pending "Setup for song creation"
    raise
    # # User visits the new song page
    # visit new_song_path

    # # User is redirected to the login page
    # expect(page).to have_selector('h1', text: 'Sign in')

    # # User logs in
    # login(user)

    # # Doesn't seem to take user to the new song
    # # page, but instead the root path
    # # New song link is in the header though
    # # so clicks that to get to the new song page
    # click_link 'New Song'

    # # User is now on the new song page
    # # and creates a song
    # expect{click_button "Create song"}.
    #   to change(Song, :count).by(1)

    # # Song is created and user is redirected to it
    # song = Song.last
    # expect(current_path).to eq("/songs/#{song.slug}")
  end
end
