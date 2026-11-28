class CreateEleitores < ActiveRecord::Migration[8.1]
  def change
    create_table :eleitores do |t|
      t.string :nome, null: false
      t.string :cpf, null: false
      t.string :titulo_eleitor, null: false
      t.date :data_nascimento, null: false
      t.string :password_digest, null: false
      t.datetime :votou_em

      t.timestamps
    end
    add_index :eleitores, :cpf, unique: true
    add_index :eleitores, :titulo_eleitor, unique: true
  end
end
