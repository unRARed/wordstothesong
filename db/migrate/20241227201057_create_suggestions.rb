class CreateSuggestions < ActiveRecord::Migration[8.0]
  def change
    create_table :suggestions do |t|
      t.references :song, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps

      # You can't be in the same song twice.
      t.index %i[song_id user_id], unique: true
    end
  end
end
