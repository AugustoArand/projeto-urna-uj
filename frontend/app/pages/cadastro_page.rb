class CadastroPage < BasePage
  def initialize(erros: [], valores: {}, **opcoes)
    super(**opcoes)
    @erros = erros
    @valores = valores.to_h.stringify_keys
  end

  def titulo = "Cadastro do eleitor"

  private

  def corpo(doc)
    doc.section(class: "cartao cartao-estreito") do
      doc.span("Etapa 1 de 2", class: "etapa")
      doc.h1(titulo)
      doc.p_("Seus dados são usados apenas para garantir que cada eleitor vote uma única vez.",
             class: "subtitulo")
      lista_erros(doc, @erros)

      formulario(doc, cadastro_path, classe: "formulario") do
        campo(doc, nome: "eleitor[nome]", rotulo: "Nome completo", valor: @valores["nome"],
                   required: "required", minlength: 3, autocomplete: "name")
        campo(doc, nome: "eleitor[cpf]", rotulo: "CPF", valor: @valores["cpf"], ajuda: "Somente números ou 000.000.000-00",
                   required: "required", inputmode: "numeric", maxlength: 14, placeholder: "000.000.000-00")
        campo(doc, nome: "eleitor[titulo_eleitor]", rotulo: "Título de eleitor", valor: @valores["titulo_eleitor"],
                   ajuda: "12 dígitos", required: "required", inputmode: "numeric", maxlength: 14)
        campo(doc, nome: "eleitor[data_nascimento]", rotulo: "Data de nascimento", tipo: "date",
                   valor: @valores["data_nascimento"], required: "required", ajuda: "É preciso ter pelo menos 16 anos")
        doc.div(class: "linha") do
          campo(doc, nome: "eleitor[password]", rotulo: "Senha", tipo: "password",
                     required: "required", minlength: 6, autocomplete: "new-password")
          campo(doc, nome: "eleitor[password_confirmation]", rotulo: "Confirme a senha", tipo: "password",
                     required: "required", minlength: 6, autocomplete: "new-password")
        end
        doc.button("Cadastrar e ir para a urna", type: "submit", class: "botao botao-largo")
      end

      doc.p_(class: "rodape-cartao") do
        doc.text("Já tem cadastro? ")
        doc.a("Entre aqui", href: entrar_path)
      end
    end
  end
end
