class ErroPage < BasePage
  def initialize(mensagem:, **opcoes)
    super(**opcoes)
    @mensagem = mensagem
  end

  def titulo = "Indisponível"

  private

  def corpo(doc)
    doc.section(class: "cartao cartao-estreito centralizado") do
      doc.h1("Ops!")
      doc.p_(@mensagem)
      doc.a("Tentar novamente", href: root_path, class: "botao")
    end
  end
end
