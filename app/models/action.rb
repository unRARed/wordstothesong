# == Schema Information
#
# Table name: actions
#
#  card_identifier :string
#  created_at      :datetime         not null
#  for             :integer
#  id              :integer          not null, primary key
#  turn_id         :integer          not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_actions_on_turn_id  (turn_id)
#

class Action < ApplicationRecord
  attribute :for, :integer, default: 1

  belongs_to :turn
  enum :for, {
    # end turn
    yield: 0,
    # draw from own library
    library: 1,
    # discard to own discard pile
    discard: 2,
    # buy from song lineup
    grocery: 3,
    # draw from song stack
    supply_chain: 4,
    # destroy card
    compost: 5,
  }, prefix: true, validate: true
end
