require "test_helper"

class FluxoEleitorTest < ActionDispatch::IntegrationTest
  def cadastrar(cpf: "52998224725")
    post "/cadastro", params: { eleitor: { nome: "Maria da Silva", cpf: cpf, titulo_eleitor: "123456789012",
                                           data_nascimento: "1990-05-10", password: "segredo123",
                                           password_confirmation: "segredo123" } }
  end

  test "urna exige cadastro/login" do
    get "/urna"
    assert_redirected_to "/entrar"
  end

  test "cadastro leva à urna, voto leva à tela FIM e não permite votar de novo" do
    get "/"
    assert_response :success

    cadastrar
    assert_redirected_to "/urna"
    follow_redirect!
    assert_select ".teclado"
    assert_select ".mensagem-sucesso", /Cadastro realizado/

    post "/urna", params: { numero: "13" }
    assert_redirected_to "/urna/fim"
    follow_redirect!
    assert_select ".fim", "FIM"
    assert_equal ["13"], FakeBackendApi.votos

    get "/urna"
    assert_redirected_to "/urna/fim"
  end

  test "cadastro inválido mostra erros da API" do
    cadastrar(cpf: "123")
    assert_response :unprocessable_content
    assert_select ".mensagem-alerta li", "CPF é inválido"
  end

  test "login e logout" do
    cadastrar
    delete "/sair"
    assert_redirected_to "/"

    post "/entrar", params: { cpf: "52998224725", password: "errada" }
    assert_response :unprocessable_content

    post "/entrar", params: { cpf: "52998224725", password: "segredo123" }
    assert_redirected_to "/urna"
  end

  test "voto em branco" do
    cadastrar
    post "/urna", params: { branco: "true" }
    assert_equal [:branco], FakeBackendApi.votos
  end

  test "backend fora do ar exibe página de erro" do
    FakeBackendApi.fora_do_ar = true
    get "/resultados"
    assert_response :service_unavailable
    assert_select "h1", "Ops!"
  end

  test "página de vídeo abre sem login" do
    get "/video"
    assert_response :success
    assert_select "h1", "Urna Cidadã"
    assert_select "video source[src='/videos/apresentacao.mp4']"
  end
end
