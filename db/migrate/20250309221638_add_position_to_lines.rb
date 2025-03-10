class AddPositionToLines < ActiveRecord::Migration[8.0]
  def change
    add_column :lines, :position, :integer, null: false
    add_index :lines, [ :song_id, :position ], unique: true
  end
end
