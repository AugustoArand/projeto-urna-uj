class Voto < ApplicationRecord
  class EleitorJaVotou < StandardError; end

  belongs_to :candidato, optional: true

  enum :tipo, { nominal: 0, branco: 1, nulo: 2 }

  validates :candidato, presence: true, if: :nominal?
  validates :candidato, absence: true, unless: :nominal?

  # Registra o voto e marca o eleitor como "votou" na mesma transação.
  # O lock pessimista impede votos duplicados em requisições concorrentes.
  def self.registrar!(eleitor:, numero: nil, branco: false)
    transaction do
      eleitor.lock!
      raise EleitorJaVotou if eleitor.votou?

      voto =
        if branco
          new(tipo: :branco)
        elsif (candidato = Candidato.find_by(numero: numero.to_s))
          new(tipo: :nominal, candidato: candidato)
        else
          new(tipo: :nulo)
        end

      voto.save!
      eleitor.update!(votou_em: Time.current)
      voto
    end
  end
end
