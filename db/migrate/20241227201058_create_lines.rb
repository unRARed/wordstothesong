class CreateLines < ActiveRecord::Migration[8.0]
  def change
    create_table :lines do |t|
      t.references :song,
        null: false, foreign_key: true, index: true
      t.references :suggestion,
        null: true, foreign_key: true, index: true
      # SQLite doesn't support array columns,
      # so we'll store JSON strings instead.
      t.string :content, default: "[]", null: false

      t.timestamps
    end
  end
end
