require "id3tag"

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

class Song < ApplicationRecord
  belongs_to :user
  belongs_to :artist

  delegate :name, to: :artist, prefix: true

  has_many :suggestions
  has_many :lines, dependent: :destroy
  has_many :turns, through: :suggestions

  validates :slug, presence: true, uniqueness: true

  before_validation :set_slug

  accepts_nested_attributes_for :lines

  scope :truncated, -> { limit(1000) }

  def self.ransackable_attributes(auth_object = nil) = [ "name" ]

  def self.ransackable_associations(auth_object = nil) = [ "artist", "lines" ]

  def to_meta_tags
    {
      title: full_name
      # description: TODO
    }
  end

  def full_name
    "#{artist_name} - #{name}"
  end

  def suggestion_for(user)
    suggestions.find_by(user: user)
  end

  def info
    {
      suggestion_count: suggestions.count,
      player_up: turns.last ?
        turns.last.user.email_address :
        "Not started",
    }
  end

  def start
    if suggestions.count < 2
      raise StandardError.
        new("Song must have at least 2 players.")
    end
    update!(started_at: Time.current)
    suggestions.sample.turns.create!
  end

  def is_started? = started_at.present?
  def to_param = slug

  rails_admin do
    list do
      field :artist do
        column_width 300
      end
      field :name
    end

    edit do
      field :name do
        required true
      end
      field :artist do
        required true
      end
      field :user do
        required true
      end
    end
  end

private

  def set_slug
    return if persisted?

    self.slug = 12.times.map { ("a".."z").to_a.sample }.join
    self.slug = "#{artist_name.parameterize}-" \
      "#{name.parameterize}-#{self.slug}".downcase
  end
end
