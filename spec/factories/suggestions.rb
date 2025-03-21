FactoryBot.define do
  factory :suggestion do
    kind { :generate }
    user
  end

  trait :generate do
    kind { :generate }
    song_name { Faker::Music::GratefulDead.song }
    artist_name { Faker::Music.band }
  end

  trait :with_song do
    song
  end
end
