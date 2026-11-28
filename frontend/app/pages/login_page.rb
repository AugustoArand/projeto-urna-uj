class LoginPage < BasePage
  def initialize(erros: [], cpf: nil, **opcoes)
    super(**opcoes)
    @erros = erros
    @cpf = cpf
  end

  def titulo = "Entrar"

  private

  def corpo(doc)
    doc.section(class: "cartao cartao-estreito") do
      doc.h1("Identificação do eleitor")
      doc.p_("Entre com o CPF e a senha informados no cadastro.", class: "subtitulo")
      lista_erros(doc, @erros)

      formulario(doc, entrar_path, classe: "formulario") do
        campo(doc, nome: "cpf", rotulo: "CPF", valor: @cpf, required: "required",
                   inputmode: "numeric", maxlength: 14, autocomplete: "username", placeholder: "000.000.000-00")
        campo(doc, nome: "password", rotulo: "Senha", tipo: "password", required: "required",
                   autocomplete: "current-password")
        doc.button("Entrar", type: "submit", class: "botao botao-largo")
      end

      doc.p_(class: "rodape-cartao") do
        doc.text("Ainda não se cadastrou? ")
        doc.a("Faça seu cadastro", href: cadastro_path)
      end
    end
  end
end
