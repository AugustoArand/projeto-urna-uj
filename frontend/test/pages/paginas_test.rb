require "test_helper"

class PaginasTest < ActiveSupport::TestCase
  test "layout gera HTML5 válido com título e CSS" do
    pagina = InicioPage.new
    assert pagina.to_html.start_with?("<!DOCTYPE html>")
    documento = html(pagina)
    assert_equal "Início · Voto Jovem", documento.at_css("title").text
    assert documento.at_css('link[rel=stylesheet][href="/estilo.css"]')
  end

  test "formulário de cadastro inclui token CSRF, campos e mantém valores" do
    documento = html(CadastroPage.new(csrf_token: "abc", erros: ["CPF é inválido"], valores: { nome: "Maria" }))
    form = documento.at_css("form.formulario")
    assert_equal "/cadastro", form["action"]
    assert_equal "abc", form.at_css("input[name=authenticity_token]")["value"]
    %w[nome cpf titulo_eleitor data_nascimento password password_confirmation].each do |campo|
      assert form.at_css("input[name='eleitor[#{campo}]']"), "faltando campo #{campo}"
    end
    assert_equal "Maria", form.at_css("input[name='eleitor[nome]']")["value"]
    assert_includes documento.at_css(".mensagem-alerta").text, "CPF é inválido"
  end

  test "urna exibe teclado e embute candidatos escapados no data attribute" do
    candidatos = [{ "numero" => "13", "nome" => "Ana <script>", "partido" => "PDA" }]
    pagina = UrnaPage.new(eleitor: { "nome" => "Maria" }, cargo: "Presidente", candidatos: candidatos)
    documento = html(pagina)

    assert_equal 10, documento.css("button[data-digito]").size
    assert_equal %w[branco corrige confirma], documento.css("button[data-acao]").map { |b| b["data-acao"] }
    assert_equal candidatos, JSON.parse(documento.at_css("#urna")["data-candidatos"])
    assert_not_includes pagina.to_html, "<script>\""
  end

  test "resultados calcula percentual sobre votos válidos" do
    resultado = FakeBackendApi.new.resultados.corpo
    documento = html(ResultadosPage.new(resultado: resultado))
    lider = documento.at_css("tr.lider")
    assert_includes lider.text, "Ana Souza"
    assert_includes lider.text, "100,0%"
  end

  test "vídeo de apresentação traz player com capa, fonte mp4 e link no menu" do
    documento = html(VideoPage.new)
    video = documento.at_css("video#video-apresentacao")
    assert video, "faltando o player"
    assert_equal "/videos/apresentacao-capa.jpg", video["poster"]
    assert_equal "/videos/apresentacao.mp4", video.at_css("source")["src"]
    assert documento.at_css('script[src="/video.js"]')
    assert_equal "/video", documento.at_css(".menu a", text: "Vídeo Apresentação")["href"]
  end

  test "início mostra a parceria com a UNIJORGE e o menu marca a página atual" do
    documento = html(InicioPage.new)
    assert_includes documento.at_css(".parceria h2").text, "Centro Universitário Jorge Amado"
    logo = documento.at_css(".parceria-logo img")
    assert_equal "/unijorge-logo.png", logo["src"]
    assert_includes logo["alt"], "UNIJORGE"
    assert_equal "Voto Jovem", documento.at_css(".marca").text.strip.delete_prefix("▣").strip

    menu = html(ResultadosPage.new(resultado: FakeBackendApi.new.resultados.corpo)).css(".menu a[aria-current=page]")
    assert_equal ["Resultados"], menu.map(&:text)
  end

  test "início traz a cartilha com sinais de alerta, passos, atitudes e links externos seguros" do
    documento = html(InicioPage.new)
    cartilha = documento.at_css("section#cartilha")
    assert_equal "Antes de compartilhar, verifique!", cartilha.at_css("h2").text
    assert_equal 6, cartilha.css(".cartilha-alerta").size
    assert_equal 6, cartilha.css(".cartilha-passos li").size
    assert cartilha.at_css(".cartilha-faca li") && cartilha.at_css(".cartilha-evite li")
    cartilha.css(".cartilha-links a").each do |link|
      assert link["href"].start_with?("https://")
      assert_equal "noopener noreferrer", link["rel"]
    end
    assert documento.at_css('script[src="/cartilha.js"]')
  end
end
