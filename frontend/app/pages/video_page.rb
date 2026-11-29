# Página de apresentação do projeto em vídeo: player vertical em moldura de
# celular ao lado da missão do projeto. O vídeo fica em public/videos/.
class VideoPage < BasePage
  VIDEO = "/videos/apresentacao.mp4".freeze
  CAPA = "/videos/apresentacao-capa.jpg".freeze
  DURACAO = "1min29".freeze

  PILARES = [
    ["🗳️", "Simular o voto", "Uma urna eletrônica educativa, com visor e teclado como a real, para quem vai votar pela primeira vez."],
    ["🔎", "Combater a desinformação", "Conversa orientada sobre fake news e conteúdos gerados por inteligência artificial em ano eleitoral."],
    ["🎓", "Aproximar universidade e escola", "Estudantes de tecnologia levam o que constroem em sala para turmas do Ensino Médio."]
  ].freeze

  def titulo = "Vídeo Apresentação"
  def scripts = ["/video.js"]

  private

  def corpo(doc)
    doc.section(class: "video-hero") do
      doc.span("Projeto de Extensão Urna Cidadã · 2026.2", class: "video-selo")
      doc.h1(NOME_SISTEMA)
      doc.p_("Simulação educativa do voto eletrônico e combate à desinformação em ano eleitoral",
             class: "subtitulo")
    end

    doc.div(class: "video-grade") do
      player(doc)
      missao(doc)
    end
  end

  def player(doc)
    doc.figure(class: "video-moldura", id: "video-moldura") do
      doc.div(class: "video-tela") do
        doc.video(id: "video-apresentacao", controls: "controls", playsinline: "playsinline",
                  preload: "metadata", poster: CAPA, "aria-describedby" => "video-legenda") do
          doc.source(src: VIDEO, type: "video/mp4")
          doc.p_ do
            doc.text("Seu navegador não reproduz vídeos. ")
            doc.a("Baixe o vídeo", href: VIDEO)
            doc.text(".")
          end
        end
        doc.button(type: "button", class: "video-play", id: "video-play", hidden: "hidden",
                   "aria-label" => "Assistir ao vídeo de apresentação") do
          doc.span("▶", class: "video-play-icone", "aria-hidden" => "true")
        end
      end
      doc.figcaption("Equipe apresentando a missão do projeto e a urna em funcionamento",
                     id: "video-legenda", class: "video-legenda")
    end
  end

  def missao(doc)
    doc.section(class: "video-missao", "aria-labelledby" => "titulo-missao") do
      doc.h2("Nossa missão", id: "titulo-missao")
      doc.p_("Preparar jovens eleitores para votar com segurança e senso crítico: entender como " \
             "funciona a urna eletrônica e saber reconhecer conteúdos falsos ou manipulados " \
             "antes de compartilhar.")

      doc.ul(class: "video-pilares") do
        PILARES.each do |icone, nome, descricao|
          doc.li(class: "video-pilar") do
            doc.span(icone, class: "video-pilar-icone", "aria-hidden" => "true")
            doc.div do
              doc.h3(nome)
              doc.p_(descricao)
            end
          end
        end
      end

      doc.ul(class: "video-chips", "aria-label" => "Informações do vídeo") do
        doc.li("⏱ #{DURACAO}")
        doc.li("ODS 16 · Paz, Justiça e Instituições Eficazes")
        doc.li("ODS 4 · Educação de Qualidade")
      end

      doc.div(class: "acoes") do
        doc.a("Experimentar a urna", href: eleitor_nome ? urna_path : cadastro_path, class: "botao")
        doc.a("Ver apuração", href: resultados_path, class: "botao botao-secundario")
      end
    end
  end
end
