require "test_helper"

class EleitorTest < ActiveSupport::TestCase
  test "normaliza CPF e título removendo a pontuação" do
    eleitor = criar_eleitor(titulo_eleitor: "1234 5678 9012")
    assert_equal "52998224725", eleitor.cpf
    assert_equal "123456789012", eleitor.titulo_eleitor
  end

  test "rejeita CPF com dígito verificador inválido" do
    eleitor = Eleitor.new(nome: "João", cpf: "529.982.247-26", titulo_eleitor: "123456789012",
                          data_nascimento: Date.new(1990, 1, 1), password: "segredo123")
    assert_not eleitor.valid?
    assert_includes eleitor.errors.full_messages, "CPF é inválido"
  end

  test "rejeita CPF com todos os dígitos iguais" do
    assert_not ValidacaoDocumentos.cpf_valido?("111.111.111-11")
  end

  test "exige idade mínima de 16 anos" do
    eleitor = Eleitor.new(nome: "Jovem", cpf: CPF_VALIDO, titulo_eleitor: "123456789012",
                          data_nascimento: 15.years.ago.to_date, password: "segredo123")
    assert_not eleitor.valid?
    assert eleitor.errors.added?(:data_nascimento, :idade_minima, idade: 16)
  end

  test "não permite CPF duplicado" do
    criar_eleitor
    duplicado = Eleitor.new(nome: "Outra", cpf: CPF_VALIDO, titulo_eleitor: "999999999999",
                            data_nascimento: Date.new(1980, 1, 1), password: "segredo123")
    assert_not duplicado.valid?
    assert_includes duplicado.errors.full_messages, "CPF já está cadastrado"
  end

  test "token de autenticação identifica o eleitor" do
    eleitor = criar_eleitor
    token = eleitor.generate_token_for(:autenticacao)
    assert_equal eleitor, Eleitor.find_by_token_for(:autenticacao, token)
  end
end
