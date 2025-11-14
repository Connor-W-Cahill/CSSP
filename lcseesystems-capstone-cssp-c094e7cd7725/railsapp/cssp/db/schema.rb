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

ActiveRecord::Schema[7.0].define(version: 2023_03_20_151743) do
  create_table "groups", force: :cascade do |t|
    t.string "name"
    t.string "description", default: "Default Group Description", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "instance2_groups", force: :cascade do |t|
    t.integer "group_id", null: false
    t.string "instance_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id"], name: "index_instance2_groups_on_group_id"
  end

  create_table "instance2_users", force: :cascade do |t|
    t.string "user_email"
    t.string "instance_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "secret2_amis", force: :cascade do |t|
    t.string "ami_id"
    t.integer "secret_id", null: false
    t.string "instructions", default: "Default Secret Instructions", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["secret_id"], name: "index_secret2_amis_on_secret_id"
  end

  create_table "secret2_groups", force: :cascade do |t|
    t.integer "secret_id", null: false
    t.integer "group_id", null: false
    t.string "instructions", default: "Default Secret Instruction", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id"], name: "index_secret2_groups_on_group_id"
    t.index ["secret_id"], name: "index_secret2_groups_on_secret_id"
  end

  create_table "secret2_users", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "secret_id", null: false
    t.string "instructions", default: "Default Secret Instructions", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["secret_id"], name: "index_secret2_users_on_secret_id"
    t.index ["user_id"], name: "index_secret2_users_on_user_id"
  end

  create_table "secrets", force: :cascade do |t|
    t.string "secret_name", default: "", null: false
    t.string "secret_data", default: "", null: false
    t.string "secret_description", default: "Default Secret Description", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "user2_groups", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "group_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id"], name: "index_user2_groups_on_group_id"
    t.index ["user_id"], name: "index_user2_groups_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "uid"
    t.string "provider"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "instance2_groups", "groups"
  add_foreign_key "secret2_amis", "secrets"
  add_foreign_key "secret2_groups", "groups"
  add_foreign_key "secret2_groups", "secrets"
  add_foreign_key "secret2_users", "secrets"
  add_foreign_key "secret2_users", "users"
  add_foreign_key "user2_groups", "groups"
  add_foreign_key "user2_groups", "users"
end
