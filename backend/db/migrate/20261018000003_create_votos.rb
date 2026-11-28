# Os votos NÃO guardam referência ao eleitor nem timestamps,
# para que não seja possível correlacionar um voto com quem votou
# (sigilo do voto). Pelo mesmo motivo não há chave primária sequencial. O eleitor apenas recebe a marcação `votou_em`.
class CreateVotos < ActiveRecord::Migration[8.1]
  def change
    create_table :votos, id: false do |t|
      t.references :candidato, foreign_key: true, null: true
      t.integer :tipo, null: false, default: 0
    end
    add_index :votos, :tipo
  end
end
