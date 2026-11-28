class CreateCandidatos < ActiveRecord::Migration[8.1]
  def change
    create_table :candidatos do |t|
      t.string :numero, null: false
      t.string :nome, null: false
      t.string :partido, null: false
      t.string :vice

      t.timestamps
    end
    add_index :candidatos, :numero, unique: true
  end
end
