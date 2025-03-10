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

require 'rails_helper'

RSpec.describe Action, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
