# == Schema Information
#
# Table name: users
#
#  created_at      :datetime         not null
#  email_address   :string           not null
#  id              :integer          not null, primary key
#  password_digest :string           not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#

FactoryBot.define do
  factory :user do
    email_address { Faker::Internet.email }
    password { "password" }
    is_admin { false }

    factory :admin_user do
      is_admin { true }
    end
  end
end
