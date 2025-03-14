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
  belongs_to :song, optional: true
  belongs_to :user
  has_many :lines
  # has_many :turns

  validates :user_id, presence: true
  validates :song_id, uniqueness: { scope: :user_id },
    if: Proc.new { |s| s.song_id.present? }

  after_save :handle_suggestion

  def post_local = SearchAndGenerateJob.perform_later(self)

private

  def handle_suggestion
    case self.kind
    when "generate"
      self.post_local
    else
      raise NotImplementedError,
        "Kind #{self.kind} not implemented"
    end
  end
end
