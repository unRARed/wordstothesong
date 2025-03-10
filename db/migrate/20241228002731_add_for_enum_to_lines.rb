class AddForEnumToLines < ActiveRecord::Migration[8.0]
  def change
    add_column :lines, :for, :integer,
      default: 3, null: false
  end
end
