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

class Friendship < ApplicationRecord
  belongs_to :user
  belongs_to :friend, optional: true,
    class_name: 'User'

  validates :user_id, uniqueness: { scope: :friend_id }

  scope :pending, -> {
    where(accepted_at: nil, rejected_at: nil)
  }

  # TODO: Add job to remove ignored friendship requests after
  #      a certain amount of time.
end
