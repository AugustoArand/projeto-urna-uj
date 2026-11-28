require "test_helper"

class FluxoVotacaoTest < ActionDispatch::IntegrationTest
  def cadastrar(cpf: CPF_VALIDO, titulo: "123456789012")
    post "/api/eleitores", params: {
      eleitor: { nome: "Maria da Silva", cpf: cpf, titulo_eleitor: titulo,
                 data_nascimento: "1990-05-10", password: "segredo123", password_confirmation: "segredo123" }
    }, as: :json
  end

  def auth(token) = { "Authorization" => "Bearer #{token}" }

  test "cadastro, login, voto e apuração" do
    cadastrar
    assert_response :created
    assert response.parsed_body["token"].present?

    post "/api/sessao", params: { cpf: CPF_VALIDO, password: "segredo123" }, as: :json
    assert_response :ok
    token = response.parsed_body["token"]

    get "/api/eleitor", headers: auth(token)
    assert_equal false, response.parsed_body.dig("eleitor", "votou")

    post "/api/votos", params: { numero: "13" }, headers: auth(token), as: :json
    assert_response :created

    post "/api/votos", params: { numero: "22" }, headers: auth(token), as: :json
    assert_response :conflict

    get "/api/resultados"
    resultado = response.parsed_body
    assert_equal 1, resultado["total_votos"]
    assert_equal({ "numero" => "13", "votos" => 1 }, resultado["candidatos"].first.slice("numero", "votos"))
  end

  test "cadastro inválido retorna os erros" do
    cadastrar(cpf: "123")
    assert_response :unprocessable_content
    assert_includes response.parsed_body["erros"], "CPF é inválido"
  end

  test "login com senha errada é recusado" do
    cadastrar
    post "/api/sessao", params: { cpf: CPF_VALIDO, password: "errada" }, as: :json
    assert_response :unauthorized
  end

  test "votar exige autenticação" do
    post "/api/votos", params: { numero: "13" }, as: :json
    assert_response :unauthorized
  end

  test "lista candidatos" do
    get "/api/candidatos"
    assert_equal %w[13 22], response.parsed_body["candidatos"].map { |c| c["numero"] }
  end
end
