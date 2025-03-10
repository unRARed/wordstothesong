class CreateFriendships < ActiveRecord::Migration[8.0]
  def change
    create_table :friendships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :friend, null: false,
        foreign_key: { to_table: :users }
      t.datetime :accepted_at
      t.datetime :rejected_at

      # You can only be friends with someone once.
      t.index %i[user_id friend_id], unique: true

      t.timestamps
    end
  end
end
