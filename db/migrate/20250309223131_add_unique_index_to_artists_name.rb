class AddUniqueIndexToArtistsName < ActiveRecord::Migration[8.0]
  def change
    add_index :artists, :name, unique: true
  end
end
