FactoryBot.define do
  factory :line do
    add_attribute(:for) { 1 }
    song
    suggestion
  end
end
