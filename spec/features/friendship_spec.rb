require 'rails_helper'

feature 'Friendship' do
  let!(:user) { create(:user) }
  let!(:friend) { create(:user) }

  it 'is requested of another user' do
    login(user)
    visit friendships_path

    within("#friend-request") do
      fill_in "email_address", with: friend.email_address
      click_button "Add friend"
    end
    expect(page).to have_content("Friend request was sent.")
    friendship = Friendship.last

    expect(user.requested_friends).to include(friend)
    expect(friend.requests_of_friendship).
      to include(friendship)
    expect(user.externally_requested_friends).
      to include(friend)
    # Not friends just yet (need to accept)
    expect(user.friends).not_to include(friend)
  end

  it 'is accepted after other users request' do
    login(friend)
    visit friendships_path

    # Doesn't seem to take user to the new song
    # page, but instead the root path
    # New song link is in the header though
    # so clicks that to get to the new song page
    within("#friend-request") do
      fill_in "email_address", with: user.email_address
      click_button "Add friend"
    end
    expect(page).to have_content("Friend request was sent.")

    visit friendships_path
    expect(page).to have_content("Pending requests")

    using_session("user") do
      login(user)

      expect(page).to have_content("(new!) My Friends")

      visit friendships_path
      expect(page).to(
        have_selector(
          ".c-friendship__identifier",
          text: friend.email_address
        )
      )
      within(".c-friendship__actions") do
        find(".c-friendship__button-accept").click
      end
      expect(page).
        to have_content("Friend request was accepted.")
      expect(user.friends).to include(friend)
    end

    # TODO: call out for "pending request" check
  end
end
