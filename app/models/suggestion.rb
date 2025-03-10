# == Schema Information
#
# Table name: suggestions
#
#  created_at :datetime         not null
#  id         :integer          not null, primary key
#  song_id    :integer          not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_suggestions_on_song_id              (song_id)
#  index_suggestions_on_song_id_and_user_id  (song_id,user_id) UNIQUE
#  index_suggestions_on_user_id              (user_id)
#

class Suggestion < ApplicationRecord
  belongs_to :song
  belongs_to :user
  has_many :turns

  has_many :lines

  has_one :library_stack,
    -> { where(for: :user_library) },
    class_name: 'Line'
  has_one :disline,
    -> { where(for: :user_discard) },
    class_name: 'Line'
  has_one :hand_stack,
    -> { where(for: :user_hand) },
    class_name: 'Line'

  validates :song_id, uniqueness: { scope: :user_id }
end
