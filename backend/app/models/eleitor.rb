class Eleitor < ApplicationRecord
  IDADE_MINIMA = 16

  has_secure_password

  generates_token_for :autenticacao, expires_in: 2.hours

  normalizes :cpf, :titulo_eleitor, with: ->(valor) { valor.to_s.gsub(/\D/, "") }
  normalizes :nome, with: ->(valor) { valor.to_s.squish }

  validates :nome, presence: true, length: { minimum: 3, maximum: 120 }
  validates :cpf, presence: true, uniqueness: true
  validates :titulo_eleitor, presence: true, uniqueness: true
  validates :data_nascimento, presence: true
  validates :password, length: { minimum: 6 }, allow_nil: true
  validate :cpf_deve_ser_valido
  validate :titulo_deve_ser_valido
  validate :idade_minima

  def votou?
    votou_em.present?
  end

  def as_json(_options = {})
    {
      id: id,
      nome: nome,
      cpf_mascarado: "***.#{cpf[3, 3]}.#{cpf[6, 3]}-**",
      votou: votou?,
      votou_em: votou_em
    }
  end

  private

  def cpf_deve_ser_valido
    errors.add(:cpf, :invalid) if cpf.present? && !ValidacaoDocumentos.cpf_valido?(cpf)
  end

  def titulo_deve_ser_valido
    return if titulo_eleitor.blank? || ValidacaoDocumentos.titulo_valido?(titulo_eleitor)

    errors.add(:titulo_eleitor, :invalid)
  end

  def idade_minima
    return if data_nascimento.blank?

    hoje = Date.current
    idade = hoje.year - data_nascimento.year
    idade -= 1 if hoje < data_nascimento + idade.years
    errors.add(:data_nascimento, :idade_minima, idade: IDADE_MINIMA) if idade < IDADE_MINIMA
  end
end
