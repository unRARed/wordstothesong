# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_03_12_060343) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "actions", force: :cascade do |t|
    t.bigint "turn_id", null: false
    t.integer "for"
    t.string "card_identifier"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["turn_id"], name: "index_actions_on_turn_id"
  end

  create_table "artists", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["name"], name: "index_artists_on_name", unique: true
    t.index ["user_id"], name: "index_artists_on_user_id"
  end

  create_table "friendships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "friend_id", null: false
    t.datetime "accepted_at"
    t.datetime "rejected_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["friend_id"], name: "index_friendships_on_friend_id"
    t.index ["user_id", "friend_id"], name: "index_friendships_on_user_id_and_friend_id", unique: true
    t.index ["user_id"], name: "index_friendships_on_user_id"
  end

  create_table "lines", force: :cascade do |t|
    t.bigint "song_id", null: false
    t.bigint "suggestion_id"
    t.string "content", default: "[]", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "for", default: 3, null: false
    t.integer "position", null: false
    t.bigint "user_id", null: false
    t.index ["song_id", "position"], name: "index_lines_on_song_id_and_position", unique: true
    t.index ["song_id"], name: "index_lines_on_song_id"
    t.index ["suggestion_id"], name: "index_lines_on_suggestion_id"
    t.index ["user_id"], name: "index_lines_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "songs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.string "slug"
    t.datetime "started_at"
    t.datetime "paused_at"
    t.datetime "ended_at"
    t.string "name", null: false
    t.bigint "artist_id", null: false
    t.index ["artist_id"], name: "index_songs_on_artist_id"
    t.index ["slug"], name: "index_songs_on_slug", unique: true
    t.index ["user_id"], name: "index_songs_on_user_id"
  end

  create_table "suggestions", force: :cascade do |t|
    t.bigint "song_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["song_id", "user_id"], name: "index_suggestions_on_song_id_and_user_id", unique: true
    t.index ["song_id"], name: "index_suggestions_on_song_id"
    t.index ["user_id"], name: "index_suggestions_on_user_id"
  end

  create_table "turns", force: :cascade do |t|
    t.bigint "previous_turn_id"
    t.bigint "suggestion_id", null: false
    t.datetime "ended_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["previous_turn_id"], name: "index_turns_on_previous_turn_id"
    t.index ["suggestion_id"], name: "index_turns_on_suggestion_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "is_admin", default: false, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "actions", "turns"
  add_foreign_key "artists", "users"
  add_foreign_key "friendships", "users"
  add_foreign_key "friendships", "users", column: "friend_id"
  add_foreign_key "lines", "songs"
  add_foreign_key "lines", "suggestions"
  add_foreign_key "lines", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "songs", "artists"
  add_foreign_key "songs", "users"
  add_foreign_key "suggestions", "songs"
  add_foreign_key "suggestions", "users"
  add_foreign_key "turns", "suggestions"
  add_foreign_key "turns", "turns", column: "previous_turn_id"
end
