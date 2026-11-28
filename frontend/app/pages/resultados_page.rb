class ResultadosPage < BasePage
  def initialize(resultado:, **opcoes)
    super(**opcoes)
    @resultado = resultado
  end

  def titulo = "Apuração"

  private

  def corpo(doc)
    total = @resultado["total_votos"].to_i
    validos = total - @resultado["brancos"].to_i - @resultado["nulos"].to_i

    doc.section(class: "cartao") do
      doc.h1("Apuração · #{@resultado['cargo']}")
      doc.div(class: "indicadores") do
        indicador(doc, "Eleitores cadastrados", @resultado["eleitores_cadastrados"])
        indicador(doc, "Comparecimento", @resultado["eleitores_que_votaram"])
        indicador(doc, "Votos válidos", validos)
        indicador(doc, "Brancos", @resultado["brancos"])
        indicador(doc, "Nulos", @resultado["nulos"])
      end

      doc.table(class: "tabela-resultados") do
        doc.thead do
          doc.tr { %w[Nº Candidato Partido Votos %\ válidos].each { |coluna| doc.th(coluna, scope: "col") } }
        end
        doc.tbody do
          Array(@resultado["candidatos"]).each_with_index do |candidato, posicao|
            linha_candidato(doc, candidato, validos, lider: posicao.zero? && candidato["votos"].to_i.positive?)
          end
        end
      end
      doc.p_("Percentuais calculados sobre os votos válidos (excluídos brancos e nulos).", class: "ajuda")
    end
  end

  def indicador(doc, rotulo, valor)
    doc.div(class: "indicador") do
      doc.span(valor.to_i.to_s, class: "indicador-valor")
      doc.span(rotulo, class: "indicador-rotulo")
    end
  end

  def linha_candidato(doc, candidato, validos, lider:)
    votos = candidato["votos"].to_i
    percentual = validos.positive? ? (votos * 100.0 / validos) : 0

    doc.tr(**(lider ? { class: "lider" } : {})) do
      doc.td(candidato["numero"], class: "numero")
      doc.td(candidato["nome"])
      doc.td(candidato["partido"])
      doc.td(votos.to_s, class: "numero")
      doc.td(class: "percentual") do
        doc.div(class: "barra") { doc.span(style: "width: #{percentual.round(1)}%") }
        doc.span(format("%.1f%%", percentual).tr(".", ","))
      end
    end
  end
end
