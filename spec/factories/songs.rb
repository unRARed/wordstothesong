# == Schema Information
#
# Table name: songs
#
#  artist_id  :integer          not null
#  created_at :datetime         not null
#  ended_at   :datetime
#  id         :integer          not null, primary key
#  name       :string           not null
#  paused_at  :datetime
#  slug       :string
#  started_at :datetime
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_songs_on_artist_id  (artist_id)
#  index_songs_on_slug       (slug) UNIQUE
#  index_songs_on_user_id    (user_id)
#

FactoryBot.define do
  factory :song do
    slug { Faker::Internet.slug }
    name { Faker::Music::SmashingPumpkins.song }
    paused_at { nil }
    started_at { nil }
    ended_at { nil }
    user
    artist
  end
end
