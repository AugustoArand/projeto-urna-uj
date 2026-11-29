# Base de todas as páginas do frontend. Em vez de templates ERB, cada página
# monta seu HTML programaticamente com o Nokogiri::HTML5::Builder: o
# layout fica aqui e cada subclasse implementa `titulo` e `corpo(doc)`.
class BasePage
  NOME_SISTEMA = "Voto Jovem".freeze

  # Página de cada link do menu, para marcar o item ativo.
  MENU_ATIVO = {
    "VideoPage" => :video, "ResultadosPage" => :resultados, "UrnaPage" => :votar,
    "LoginPage" => :entrar, "CadastroPage" => :cadastrar
  }.freeze

  include Rails.application.routes.url_helpers

  attr_reader :csrf_token, :flash, :eleitor_nome

  def initialize(csrf_token: nil, flash: {}, eleitor_nome: nil)
    @csrf_token = csrf_token
    @flash = flash
    @eleitor_nome = eleitor_nome
  end

  def titulo
    raise NotImplementedError
  end

  def scripts
    []
  end

  def to_html
    Nokogiri::HTML5::Builder.new do |doc|
      doc.html(lang: "pt-BR") do
        doc.head { cabeca(doc) }
        doc.body(class: classe_body) do
          cabecalho(doc)
          doc.main(class: "conteudo") do
            mensagens(doc)
            corpo(doc)
          end
          rodape(doc)
        end
      end
    end.to_html
  end

  private

  def corpo(_doc)
    raise NotImplementedError
  end

  def classe_body
    "pagina-#{self.class.name.underscore.delete_suffix('_page').dasherize}"
  end

  def cabeca(doc)
    doc.meta(charset: "utf-8")
    doc.meta(name: "viewport", content: "width=device-width, initial-scale=1")
    doc.title("#{titulo} · #{NOME_SISTEMA}")
    doc.link(rel: "icon", href: "/icon.svg", type: "image/svg+xml")
    doc.link(rel: "stylesheet", href: "/estilo.css")
    scripts.each { |src| doc.script(src: src, defer: "defer") }
  end

  def cabecalho(doc)
    doc.header(class: "topo") do
      doc.a(href: root_path, class: "marca") do
        doc.span("▣", class: "marca-icone", "aria-hidden" => "true")
        doc.span(NOME_SISTEMA)
      end
      doc.nav(class: "menu", "aria-label" => "Navegação principal") do
        item_menu(doc, "Vídeo Apresentação", video_path, :video)
        item_menu(doc, "Resultados", resultados_path, :resultados)
        if eleitor_nome
          item_menu(doc, "Votar", urna_path, :votar)
          doc.span(eleitor_nome.split.first, class: "menu-usuario")
          formulario(doc, sair_path, metodo: :delete, classe: "form-sair") do
            doc.button("Sair", type: "submit", class: "link")
          end
        else
          item_menu(doc, "Entrar", entrar_path, :entrar)
          doc.a("Cadastrar", href: cadastro_path, class: "botao botao-pequeno",
                                 **(MENU_ATIVO[self.class.name] == :cadastrar ? { "aria-current" => "page" } : {}))
        end
      end
    end
  end

  def item_menu(doc, texto, href, chave)
    atributos = { href: href, class: "menu-link" }
    atributos["aria-current"] = "page" if MENU_ATIVO[self.class.name] == chave
    doc.a(texto, **atributos)
  end

  def mensagens(doc)
    { "notice" => "sucesso", "alert" => "alerta" }.each do |chave, tipo|
      next if flash[chave].blank?

      doc.div(flash[chave], class: "mensagem mensagem-#{tipo}", role: "status")
    end
  end

  def rodape(doc)
    doc.footer(class: "rodape") do
      doc.p_("#{NOME_SISTEMA} · Projeto de extensão em parceria com o Centro Universitário Jorge Amado")
    end
  end

  def lista_erros(doc, erros)
    return if erros.blank?

    doc.div(class: "mensagem mensagem-alerta", role: "alert") do
      doc.strong(erros.one? ? "Corrija o problema abaixo:" : "Corrija os problemas abaixo:")
      doc.ul { erros.each { |erro| doc.li(erro) } }
    end
  end

  # Formulário com o token CSRF exigido pelo Rails.
  def formulario(doc, acao, metodo: :post, classe: nil, &bloco)
    doc.form(action: acao, method: "post", class: classe, "accept-charset" => "UTF-8") do
      doc.input(type: "hidden", name: "_method", value: metodo.to_s) unless metodo == :post
      doc.input(type: "hidden", name: "authenticity_token", value: csrf_token)
      bloco.call
    end
  end

  def campo(doc, nome:, rotulo:, tipo: "text", valor: nil, ajuda: nil, **atributos)
    id = nome.to_s.tr("[]", "_").squeeze("_").delete_suffix("_")
    doc.div(class: "campo") do
      doc.label(rotulo, for: id)
      attrs = { type: tipo, id: id, name: nome }.merge(atributos)
      attrs[:value] = valor if valor.present?
      attrs["aria-describedby"] = "#{id}_ajuda" if ajuda
      doc.input(attrs)
      doc.small(ajuda, id: "#{id}_ajuda", class: "ajuda") if ajuda
    end
  end
end
