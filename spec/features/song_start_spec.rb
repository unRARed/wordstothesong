require 'rails_helper'

feature 'Song' do
  let(:user) { create(:user) }
  let(:song) do
    song = create(:song, user: user)
    song.suggestions.create(user: user)
    song.suggestions.create(user: create(:user))
    song
  end

  it 'starts' do
    login(user)
    visit song_path(song)

    expect{click_button "Start"}.to change(Turn, :count).by(1)
    expect(song.reload.is_started?).to eq(true)
  end
end
