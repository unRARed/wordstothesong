class AddMetaTimeStampsToSongs < ActiveRecord::Migration[8.0]
  def change
    add_column :songs, :started_at, :datetime
    add_column :songs, :paused_at, :datetime
    add_column :songs, :ended_at, :datetime
  end
end
