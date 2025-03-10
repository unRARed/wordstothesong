class AddArtistRefToSongs < ActiveRecord::Migration[8.0]
  def change
    add_column :songs, :name, :string, null: false
    add_reference :songs, :artist, null: false, foreign_key: true
  end
end
