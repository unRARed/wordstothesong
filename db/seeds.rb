# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
puts "Creating admin user"
FactoryBot.create(:user,
  email_address: "admin#{num}@example.com",
  password: "password",
  is_admin: true
)
puts "Creating 4 regular users"
4.times do |num|
  user = FactoryBot.create(:user,
    email_address: "user#{num}@example.com",
    password: "password"
  )
end
puts "Creating song for each user"
artist = FactoryBot.create(:artist, user: User.first)
User.all.each do |user|
  song = FactoryBot.create(:song, user: user, artist: artist)
  song.suggestions.create(user: user)
  random_user = nil
  loop do
    random_user = User.all.sample
    break unless random_user == user
  end
  puts "Creating friendship and suggestion in song " \
    "for user #{random_user.email_address}"
  random_user.friendships.create!(
    friend: song.user, accepted_at: Time.current
  )
  song.suggestions.create(user: random_user)
end
test_song = Song.first
test_song.update_columns slug: "TESTER"
