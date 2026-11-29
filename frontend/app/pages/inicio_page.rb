class InicioPage < BasePage
  PASSOS = [
    ["Cadastre-se", "Informe nome, CPF, título de eleitor e data de nascimento e crie uma senha."],
    ["Identifique-se", "Entre com seu CPF e senha. Cada eleitor só pode votar uma vez."],
    ["Vote na urna", "Digite o número do candidato e aperte CONFIRMA. Também é possível votar em branco."]
  ].freeze

  def titulo = "Início"
  def scripts = ["/cartilha.js"]

  private

  def corpo(doc)
    doc.section(class: "destaque") do
      doc.h1("Eleição para Presidente")
      doc.p_("Para votar, primeiro faça seu cadastro como eleitor. Depois disso a urna é liberada para você.",
             class: "subtitulo")
      doc.div(class: "acoes") do
        if eleitor_nome
          doc.a("Ir para a urna", href: urna_path, class: "botao")
        else
          doc.a("Fazer cadastro", href: cadastro_path, class: "botao")
          doc.a("Já tenho cadastro", href: entrar_path, class: "botao botao-secundario")
        end
      end
    end

    doc.ol(class: "passos") do
      PASSOS.each_with_index do |(nome, descricao), indice|
        doc.li(class: "passo") do
          doc.span((indice + 1).to_s, class: "passo-numero")
          doc.h2(nome)
          doc.p_(descricao)
        end
      end
    end

    parceria(doc)
    cartilha(doc)
  end

  # ---------- Cartilha "Antes de compartilhar, verifique!" ----------

  SINAIS_ALERTA = [
    ["📢", "Urgência e exagero", "“Compartilhe antes que apaguem!”, letras maiúsculas e muitos pontos de exclamação são táticas para você repassar sem pensar."],
    ["❓", "Sem fonte nem data", "Se não diz quem publicou, quando e onde, desconfie. Notícia antiga também é usada fora de contexto."],
    ["😡", "Apelo à emoção", "Conteúdo feito para causar raiva, medo ou indignação costuma ser criado para viralizar, não para informar."],
    ["🎭", "Áudio e vídeo estranhos", "Boca fora de sincronia com a fala, voz robótica, piscadas irregulares e luz incoerente podem indicar deepfake."],
    ["🖼️", "Prints e montagens", "Print de conversa ou de notícia é fácil de falsificar. Procure o conteúdo original no site ou perfil oficial."],
    ["🗳️", "Boatos sobre a eleição", "Datas, locais de votação ou regras da urna diferentes do que informa a Justiça Eleitoral são sinal claro de golpe."]
  ].freeze

  PASSOS_CHECAGEM = [
    ["Pare antes de repassar", "Respire. Se o conteúdo te deixou com raiva ou com pressa, é hora de checar."],
    ["Leia além do título", "Títulos chamativos muitas vezes não dizem o mesmo que o texto."],
    ["Confira quem publicou", "O site ou o perfil é conhecido? O endereço imita o de um veículo de verdade?"],
    ["Veja a data", "Uma notícia verdadeira de anos atrás pode virar mentira quando compartilhada hoje."],
    ["Busque em outras fontes", "Se for verdade, outros veículos e agências de checagem também vão noticiar."],
    ["Pesquise a imagem", "Use a busca reversa de imagens para descobrir onde e quando a foto apareceu pela primeira vez."]
  ].freeze

  ATITUDES_FACA = [
    "Consulte os canais oficiais da Justiça Eleitoral sobre datas, locais e regras do voto.",
    "Diversifique suas fontes de informação.",
    "Converse com professores e família quando tiver dúvida.",
    "Denuncie conteúdo falso na própria rede social.",
    "Avise com respeito quem compartilhou algo falso, mostrando a checagem."
  ].freeze

  ATITUDES_EVITE = [
    "Compartilhar sem ler até o fim.",
    "Repassar correntes com “urgente” ou “divulgue ao máximo”.",
    "Confiar em prints, áudios ou vídeos sem origem.",
    "Espalhar boatos sobre a urna ou o resultado da eleição.",
    "Atacar ou expor pessoas que pensam diferente."
  ].freeze

  ONDE_CHECAR = [
    ["Fato ou Boato · Justiça Eleitoral", "https://www.justicaeleitoral.jus.br/fato-ou-boato/"],
    ["Aos Fatos", "https://www.aosfatos.org/"],
    ["Projeto Comprova", "https://projetocomprova.com.br/"]
  ].freeze

  def cartilha(doc)
    doc.section(class: "cartilha", id: "cartilha", "aria-labelledby" => "titulo-cartilha") do
      doc.header(class: "cartilha-cabecalho") do
        doc.span("Cartilha", class: "etapa")
        doc.h2("Antes de compartilhar, verifique!", id: "titulo-cartilha")
        doc.p_("Notícias falsas e conteúdos criados por inteligência artificial circulam rápido nas redes " \
               "sociais, nos grupos de mensagens e até em veículos de comunicação. Em ano eleitoral, " \
               "informação errada pode influenciar o seu voto. Veja como se proteger.",
               class: "subtitulo")
        doc.button("🖨️ Imprimir cartilha", type: "button", class: "botao botao-secundario cartilha-imprimir",
                                             id: "cartilha-imprimir", hidden: "hidden")
      end

      doc.h3("1. Sinais de alerta", class: "cartilha-titulo")
      doc.ul(class: "cartilha-alertas") do
        SINAIS_ALERTA.each do |icone, nome, descricao|
          doc.li(class: "cartilha-alerta") do
            doc.span(icone, class: "cartilha-icone", "aria-hidden" => "true")
            doc.h4(nome)
            doc.p_(descricao)
          end
        end
      end

      doc.h3("2. Como checar em 6 passos", class: "cartilha-titulo")
      doc.ol(class: "cartilha-passos") do
        PASSOS_CHECAGEM.each do |nome, descricao|
          doc.li do
            doc.strong(nome)
            doc.span(descricao)
          end
        end
      end

      doc.h3("3. Atitudes do estudante", class: "cartilha-titulo")
      doc.div(class: "cartilha-atitudes") do
        lista_atitudes(doc, "Faça", "✓", ATITUDES_FACA, "faca")
        lista_atitudes(doc, "Evite", "✕", ATITUDES_EVITE, "evite")
      end

      doc.div(class: "cartilha-regra", role: "note") do
        doc.strong("Regra de ouro: ")
        doc.text("na dúvida, não compartilhe.")
      end

      doc.h3("4. Onde checar", class: "cartilha-titulo")
      doc.ul(class: "cartilha-links") do
        ONDE_CHECAR.each do |nome, url|
          doc.li { doc.a("#{nome} ↗", href: url, target: "_blank", rel: "noopener noreferrer") }
        end
      end
    end
  end

  def lista_atitudes(doc, titulo, simbolo, itens, tipo)
    doc.div(class: "cartilha-coluna cartilha-#{tipo}") do
      doc.h4 do
        doc.span(simbolo, class: "cartilha-simbolo", "aria-hidden" => "true")
        doc.text(titulo)
      end
      doc.ul { itens.each { |item| doc.li(item) } }
    end
  end

  def parceria(doc)
    doc.section(class: "parceria", "aria-labelledby" => "titulo-parceria") do
      doc.div(class: "parceria-logo") do
        doc.img(src: "/unijorge-logo.png", alt: "Logo do Centro Universitário Jorge Amado (UNIJORGE)",
                width: "171", height: "49")
      end
      doc.div(class: "parceria-texto") do
        doc.span("Parceria", class: "etapa")
        doc.h2("Projeto desenvolvido em parceria com o Centro Universitário Jorge Amado",
               id: "titulo-parceria")
        doc.p_("O #{NOME_SISTEMA} nasceu como projeto de extensão dos cursos de Análise e " \
               "Desenvolvimento de Sistemas e Sistemas de Informação da UNIJORGE, em Salvador – BA. " \
               "Estudantes levam o que constroem em sala para escolas do Ensino Médio, ajudando " \
               "jovens a entender o voto eletrônico e a identificar a desinformação.")
        doc.ul(class: "video-chips", "aria-label" => "Sobre o projeto") do
          doc.li("Extensão Curricular 2026.2")
          doc.li("ODS 16 · Instituições Eficazes")
          doc.li("ODS 4 · Educação de Qualidade")
        end
        doc.div(class: "acoes") do
          doc.a("Conheça a missão em vídeo", href: video_path, class: "botao botao-secundario")
        end
      end
    end
  end
end
