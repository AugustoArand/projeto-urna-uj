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

ActiveRecord::Schema[8.1].define(version: 2026_10_18_000003) do
  create_table "candidatos", force: :cascade do |t|
    t.string "numero", null: false
    t.string "nome", null: false
    t.string "partido", null: false
    t.string "vice"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["numero"], name: "index_candidatos_on_numero", unique: true
  end

  create_table "eleitores", force: :cascade do |t|
    t.string "nome", null: false
    t.string "cpf", null: false
    t.string "titulo_eleitor", null: false
    t.date "data_nascimento", null: false
    t.string "password_digest", null: false
    t.datetime "votou_em"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cpf"], name: "index_eleitores_on_cpf", unique: true
    t.index ["titulo_eleitor"], name: "index_eleitores_on_titulo_eleitor", unique: true
  end

  create_table "votos", id: false, force: :cascade do |t|
    t.integer "candidato_id"
    t.integer "tipo", default: 0, null: false
    t.index ["candidato_id"], name: "index_votos_on_candidato_id"
    t.index ["tipo"], name: "index_votos_on_tipo"
  end

  add_foreign_key "votos", "candidatos"
end
