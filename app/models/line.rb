class Line < ApplicationRecord
  attribute :for, :integer, default: 3

  belongs_to :song, dependent: :destroy
  belongs_to :user
  belongs_to :suggestion, optional: true, dependent: :destroy

  has_one :artist, through: :song

  positioned on: :song

  enum :for, {
    song_supply_chain: 0,
    song_grocery: 1,
    song_compost: 2,
    user_library: 3,
    user_discard: 4,
    user_hand: 5,
  }, prefix: true, validate: true

  def identifiers
    JSON.parse(self[:content])
  end

  def shuffle
    self[:content] = identifiers.shuffle.to_json
    self.save
  end

  rails_admin do
    list do
      field :artist do
        column_width 200
      end

      field :song do
        column_width 200
      end
      field :content
    end

    edit do
      field :content do
        required true
      end
    end
  end
end
