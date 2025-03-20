# == Schema Information
#
# Table name: users
#
#  id              :integer          not null, primary key
#  email_address   :string           not null
#  password_digest :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#

class User < ApplicationRecord
  include EmailAddressVerification

  has_secure_password
  has_email_address_verification

  has_many :sessions, dependent: :destroy
  has_many :artists, dependent: :nullify
  has_many :friendships, dependent: :destroy
  has_many :pending_friendships,
    -> { where(accepted_at: nil, rejected_at: nil) },
    class_name: "Friendship"
  # has_many :friends,
  #   through: :friendships,
  #   class_name: "User"
  has_many :requested_friends,
    through: :pending_friendships,
    class_name: "User",
    source: :friend
  has_many :requests_of_friendship,
    -> {
      where(
        accepted_at: nil,
        rejected_at: nil
      )
    },
    foreign_key: :friend_id,
    class_name: "Friendship"
  has_many :externally_requested_friends,
    -> {
      joins("INNER JOIN friendships ON " \
        "friendships.friend_id = users.id AND " \
        "accepted_at IS NULL AND rejected_at IS NULL"
      )
    },
    foreign_key: "friendships.user_id",
    class_name: "User"
  has_many :friends,
    -> (user) {
      # include both friends user added and
      # friends that added the user
      joins(
         "INNER JOIN friendships ON
         friendships.accepted_at IS NOT NULL AND
         (friendships.user_id = users.id OR
          friendships.friend_id = users.id)"
      ).
      unscope(:where).
      where("friendships.id is not null").
      where(
        "#{user.id} IN
        (friendships.user_id, friendships.friend_id)"
      ).
      # exclude the calling user
      where("users.id <> #{user.id}")
    },
    class_name: "User",
    foreign_key: :id


  normalizes :email_address, with: ->(e) { e.strip.downcase }

  def friend_requests
    Friendship.where(
      id: (pending_friendships.pluck(:id) +
        requests_of_friendship.pluck(:id)
      )
    )
  end

  def verify = update!(is_verified: true)

  rails_admin do
    list do
      field :email_address
      field :is_admin
    end

    edit do
      field :email_address do
        required true
      end
      field :is_admin
    end
  end
end
