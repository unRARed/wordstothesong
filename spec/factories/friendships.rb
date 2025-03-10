# == Schema Information
#
# Table name: friendships
#
#  accepted_at :datetime
#  created_at  :datetime         not null
#  friend_id   :integer          not null
#  id          :integer          not null, primary key
#  rejected_at :datetime
#  updated_at  :datetime         not null
#  user_id     :integer          not null
#
# Indexes
#
#  index_friendships_on_friend_id              (friend_id)
#  index_friendships_on_user_id                (user_id)
#  index_friendships_on_user_id_and_friend_id  (user_id,friend_id) UNIQUE
#

FactoryBot.define do
  factory :friendship do
    user { nil }
    friend { nil }
    accepted_at { "2024-12-28 16:04:57" }
  end
end
