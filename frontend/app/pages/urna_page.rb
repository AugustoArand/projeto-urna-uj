# Tela da urna: à esquerda o visor, à direita o teclado numérico.
# O comportamento (digitar, CORRIGE, BRANCO, CONFIRMA) fica em public/urna.js,
# que lê a lista de candidatos do atributo data-candidatos.
class UrnaPage < BasePage
  TECLAS = [%w[1 2 3], %w[4 5 6], %w[7 8 9], [nil, "0", nil]].freeze

  def initialize(eleitor:, cargo:, candidatos:, **opcoes)
    super(**opcoes)
    @eleitor = eleitor
    @cargo = cargo.presence || "Presidente"
    @candidatos = candidatos
  end

  def titulo = "Urna"
  def scripts = ["/urna.js"]

  private

  def corpo(doc)
    doc.p_(class: "etapa-urna") do
      doc.span("Etapa 2 de 2", class: "etapa")
      doc.text(" Eleitor: #{@eleitor['nome']}")
    end

    doc.div(class: "urna", id: "urna", "data-candidatos" => @candidatos.to_json) do
      visor(doc)
      teclado(doc)
    end

    formulario(doc, urna_path, classe: "form-voto") do
      doc.input(type: "hidden", name: "numero", id: "voto-numero")
      doc.input(type: "hidden", name: "branco", id: "voto-branco", value: "false")
    end

    sem_javascript(doc)
  end

  def visor(doc)
    doc.section(class: "visor", "aria-live" => "polite", "aria-label" => "Visor da urna") do
      doc.div(class: "visor-conteudo") do
        doc.p_("SEU VOTO PARA", class: "visor-rotulo", id: "visor-rotulo", hidden: "hidden")
        doc.h2(@cargo.upcase, class: "visor-cargo")
        doc.div(class: "visor-numero", id: "visor-numero") do
          doc.span("Número:", class: "visor-legenda")
          2.times { doc.span("", class: "digito") }
        end
        doc.div(class: "visor-candidato", id: "visor-candidato") do
          doc.p_ { doc.span("Nome: ", class: "visor-legenda"); doc.strong("", id: "candidato-nome") }
          doc.p_ { doc.span("Partido: ", class: "visor-legenda"); doc.strong("", id: "candidato-partido") }
          doc.p_ { doc.span("Vice: ", class: "visor-legenda"); doc.strong("", id: "candidato-vice") }
        end
        doc.p_("", class: "visor-aviso", id: "visor-aviso")
      end
      doc.div(class: "visor-instrucoes", id: "visor-instrucoes", hidden: "hidden") do
        doc.p_("Aperte a tecla:")
        doc.p_ { doc.strong("CONFIRMA", class: "texto-verde"); doc.text(" para CONFIRMAR este voto") }
        doc.p_ { doc.strong("CORRIGE", class: "texto-laranja"); doc.text(" para REINICIAR este voto") }
      end
    end
  end

  def teclado(doc)
    doc.section(class: "teclado", "aria-label" => "Teclado da urna") do
      doc.div(class: "teclado-marca") { doc.text("URNA"); doc.br; doc.text("ELETRÔNICA") }
      doc.div(class: "teclas-numeros") do
        TECLAS.flatten.each do |tecla|
          if tecla
            doc.button(tecla, type: "button", class: "tecla", "data-digito" => tecla)
          else
            doc.span(class: "tecla-vazia")
          end
        end
      end
      doc.div(class: "teclas-acao") do
        doc.button("BRANCO", type: "button", class: "tecla-acao tecla-branco", "data-acao" => "branco")
        doc.button("CORRIGE", type: "button", class: "tecla-acao tecla-corrige", "data-acao" => "corrige")
        doc.button("CONFIRMA", type: "button", class: "tecla-acao tecla-confirma", "data-acao" => "confirma")
      end
    end
  end

  def sem_javascript(doc)
    doc.noscript do
      doc.div(class: "cartao") do
        doc.p_("Seu navegador está sem JavaScript. Vote pelo formulário abaixo:")
        formulario(doc, urna_path, classe: "formulario") do
          campo(doc, nome: "numero", rotulo: "Número do candidato", inputmode: "numeric", maxlength: 2)
          doc.button("Confirmar voto", type: "submit", class: "botao")
        end
        formulario(doc, urna_path) do
          doc.input(type: "hidden", name: "branco", value: "true")
          doc.button("Votar em branco", type: "submit", class: "botao botao-secundario")
        end
      end
    end
  end
end
