class CreateActions < ActiveRecord::Migration[8.0]
  def change
    create_table :actions do |t|
      t.references :turn, null: false, foreign_key: true
      t.integer :for
      t.string :card_identifier

      t.timestamps
    end
  end
end
