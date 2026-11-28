class FimPage < BasePage
  def initialize(eleitor:, **opcoes)
    super(**opcoes)
    @eleitor = eleitor
  end

  def titulo = "Voto registrado"
  def scripts = ["/urna.js"]

  private

  def corpo(doc)
    doc.div(class: "urna urna-fim") do
      doc.section(class: "visor visor-fim", id: "visor-fim") do
        doc.p_("FIM", class: "fim")
        doc.p_("VOTOU", class: "fim-votou")
      end
    end

    doc.section(class: "cartao cartao-estreito centralizado") do
      doc.h1("Obrigado, #{@eleitor['nome'].to_s.split.first}!")
      votou_em = Time.zone.parse(@eleitor["votou_em"].to_s)
      doc.p_("Seu voto foi registrado#{" em #{I18n.l(votou_em, format: '%d/%m/%Y às %H:%M')}" if votou_em}.")
      doc.p_("O voto é secreto: o sistema registra que você votou, mas não em quem.", class: "subtitulo")
      doc.div(class: "acoes") do
        doc.a("Ver apuração", href: resultados_path, class: "botao")
        formulario(doc, sair_path, metodo: :delete) do
          doc.button("Sair", type: "submit", class: "botao botao-secundario")
        end
      end
    end
  end
end
