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

ActiveRecord::Schema[8.1].define(version: 2026_05_21_134916) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "admins", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.datetime "locked_at"
    t.string "name", default: "", null: false
    t.integer "sign_in_count", default: 0, null: false
    t.string "unlock_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admins_on_email", unique: true
    t.index ["unlock_token"], name: "index_admins_on_unlock_token", unique: true
  end

  create_table "jwt_denylist", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "exp", null: false
    t.string "jti", null: false
    t.datetime "updated_at", null: false
    t.index ["jti"], name: "index_jwt_denylist_on_jti"
  end

  create_table "master_tasks", force: :cascade do |t|
    t.datetime "close_at"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.integer "repeat", null: false
    t.string "schedule", array: true
    t.datetime "start_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_master_tasks_on_user_id"
  end

  create_table "master_tasks_tags", id: false, force: :cascade do |t|
    t.bigint "master_task_id"
    t.bigint "tag_id"
    t.index ["master_task_id"], name: "index_master_tasks_tags_on_master_task_id"
    t.index ["tag_id"], name: "index_master_tasks_tags_on_tag_id"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.boolean "system", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "tags_tasks", id: false, force: :cascade do |t|
    t.bigint "tag_id"
    t.bigint "task_id"
    t.index ["tag_id"], name: "index_tags_tasks_on_tag_id"
    t.index ["task_id"], name: "index_tags_tasks_on_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "date"
    t.text "description"
    t.bigint "master_task_id"
    t.string "name"
    t.integer "status", default: 0, null: false, comment: "0 - new, 1 - in process, 2 - complete"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["master_task_id"], name: "index_tasks_on_master_task_id"
    t.index ["user_id"], name: "index_tasks_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.string "name", default: "", null: false
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "master_tasks", "users"
  add_foreign_key "master_tasks_tags", "master_tasks", on_delete: :cascade
  add_foreign_key "master_tasks_tags", "tags", on_delete: :cascade
  add_foreign_key "tags_tasks", "tags", on_delete: :cascade
  add_foreign_key "tags_tasks", "tasks", on_delete: :cascade
  add_foreign_key "tasks", "master_tasks", on_delete: :nullify
  add_foreign_key "tasks", "users", on_delete: :restrict
end
