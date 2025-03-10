class AddUserRefToLines < ActiveRecord::Migration[8.0]
  def change
    add_reference :lines, :user, null: false, foreign_key: true
  end
end
