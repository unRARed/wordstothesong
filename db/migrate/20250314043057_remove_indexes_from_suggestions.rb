class RemoveIndexesFromSuggestions < ActiveRecord::Migration[8.0]
  def change
    # remove_index :suggestions,
    #   name: "index_suggestions_on_song_id_and_user_id"
    remove_index :suggestions,
      name: "index_suggestions_on_song_id"

    add_column :suggestions, :kind, :string,
      default: "generation", null: false
    add_column :suggestions, :song_name, :string
    add_column :suggestions, :artist_name, :string

    change_column_null :suggestions, :song_id, true
  end
end
