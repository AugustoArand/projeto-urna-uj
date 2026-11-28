class InicioPage < BasePage
  PASSOS = [
    ["Cadastre-se", "Informe nome, CPF, título de eleitor e data de nascimento e crie uma senha."],
    ["Identifique-se", "Entre com seu CPF e senha. Cada eleitor só pode votar uma vez."],
    ["Vote na urna", "Digite o número do candidato e aperte CONFIRMA. Também é possível votar em branco."]
  ].freeze

  def titulo = "Início"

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
  end
end
