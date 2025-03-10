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

FactoryBot.define do
  factory :turn do
    suggestion
    ended_at { nil }
    association(:previous_turn, factory: :turn)
  end
end
