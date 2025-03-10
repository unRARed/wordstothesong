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

FactoryBot.define do
  factory :action do
    turn { nil }
    add_attribute(:for) { 1 }
  end
end
