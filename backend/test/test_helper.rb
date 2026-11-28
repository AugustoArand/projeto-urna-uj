ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: 1)
    fixtures :all

    CPF_VALIDO = "529.982.247-25"
    CPF_VALIDO_2 = "111.444.777-35"

    def criar_eleitor(**atributos)
      Eleitor.create!({
        nome: "Maria da Silva",
        cpf: CPF_VALIDO,
        titulo_eleitor: "123456789012",
        data_nascimento: Date.new(1990, 5, 10),
        password: "segredo123"
      }.merge(atributos))
    end
  end
end
