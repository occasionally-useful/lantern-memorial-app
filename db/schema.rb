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

ActiveRecord::Schema[7.1].define(version: 2026_02_15_090003) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "biographies", force: :cascade do |t|
    t.bigint "memorial_id", null: false
    t.text "content"
    t.integer "version"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["memorial_id"], name: "index_biographies_on_memorial_id"
  end

  create_table "contributors", force: :cascade do |t|
    t.bigint "memorial_id", null: false
    t.string "name"
    t.string "email"
    t.string "token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "relationship"
    t.text "personal_note"
    t.boolean "send_biography", default: false
    t.string "status", default: "invited"
    t.integer "session_limit"
    t.integer "sessions_used", default: 0
    t.string "preset_relationship"
    t.boolean "link_active", default: true
    t.datetime "first_access_at"
    t.datetime "last_access_at"
    t.index ["memorial_id"], name: "index_contributors_on_memorial_id"
    t.index ["token"], name: "index_contributors_on_token", unique: true
  end

  create_table "memorials", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name"
    t.date "birth_date"
    t.date "death_date"
    t.string "photo_url"
    t.text "description"
    t.string "invite_token"
    t.boolean "published"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nickname"
    t.text "about_text"
    t.string "birthplace"
    t.boolean "birth_date_approximate", default: false
    t.jsonb "places", default: []
    t.jsonb "key_people", default: []
    t.jsonb "seed_questions", default: []
    t.string "status", default: "draft"
    t.datetime "activated_at"
    t.integer "wizard_step", default: 1
    t.boolean "notify_on_memory", default: true
    t.boolean "notify_on_complete", default: true
    t.boolean "notify_on_biography", default: true
    t.index ["invite_token"], name: "index_memorials_on_invite_token", unique: true
    t.index ["user_id"], name: "index_memorials_on_user_id"
  end

  create_table "memories", force: :cascade do |t|
    t.bigint "memorial_id", null: false
    t.bigint "contributor_id", null: false
    t.string "audio_url"
    t.text "transcript"
    t.integer "duration_seconds"
    t.datetime "recorded_at"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "original_transcript"
    t.datetime "edited_at"
    t.jsonb "exchanges", default: []
    t.jsonb "extracted_people", default: []
    t.jsonb "extracted_places", default: []
    t.jsonb "extracted_periods", default: []
    t.index ["contributor_id"], name: "index_memories_on_contributor_id"
    t.index ["memorial_id"], name: "index_memories_on_memorial_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "avatar_url"
    t.boolean "notification_email", default: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "biographies", "memorials"
  add_foreign_key "contributors", "memorials"
  add_foreign_key "memorials", "users"
  add_foreign_key "memories", "contributors"
  add_foreign_key "memories", "memorials"
end
