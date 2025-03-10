# == Schema Information
#
# Table name: artists
#
#  created_at :datetime         not null
#  id         :integer          not null, primary key
#  name       :string
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_artists_on_name     (name) UNIQUE
#  index_artists_on_user_id  (user_id)
#

require 'rails_helper'

RSpec.describe Artist, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
