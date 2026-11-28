class Candidato < ApplicationRecord
  has_many :votos, dependent: :restrict_with_error

  validates :numero, presence: true, uniqueness: true, format: { with: /\A\d{2}\z/ }
  validates :nome, :partido, presence: true

  def as_json(_options = {})
    { numero: numero, nome: nome, partido: partido, vice: vice }
  end
end
