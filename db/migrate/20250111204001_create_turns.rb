class CreateTurns < ActiveRecord::Migration[8.0]
  def change
    create_table :turns do |t|
      # first turn has no previous turn
      t.references :previous_turn, null: true,
        foreign_key: { to_table: :turns },
        default: nil, index: true
      t.references :suggestion, null: false, foreign_key: true,
        index: true
      t.datetime :ended_at

      t.timestamps
    end
  end
end
