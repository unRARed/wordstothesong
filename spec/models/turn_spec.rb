# == Schema Information
#
# Table name: turns
#
#  created_at       :datetime         not null
#  ended_at         :datetime
#  id               :integer          not null, primary key
#  previous_turn_id :integer
#  suggestion_id    :integer          not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_turns_on_previous_turn_id  (previous_turn_id)
#  index_turns_on_suggestion_id     (suggestion_id)
#

require 'rails_helper'

RSpec.describe Turn, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
