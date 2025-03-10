# == Schema Information
#
# Table name: artists
#
#  created_at :datetime         not null
#  id         :integer          not null, primary key
#  name       :string
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_artists_on_name     (name) UNIQUE
#  index_artists_on_user_id  (user_id)
#

class Artist < ApplicationRecord
  belongs_to :user
  has_many :songs

  validates :name, presence: true, uniqueness: true

    def self.ransackable_attributes(auth_object = nil)
      [ "name" ]
    end
end
