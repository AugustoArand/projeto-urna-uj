class CadastrosController < ApplicationController
  CAMPOS = %i[nome cpf titulo_eleitor data_nascimento password password_confirmation].freeze

  def new
    return redirect_to urna_path if session[:token].present?

    renderizar CadastroPage
  end

  def create
    dados = params.require(:eleitor).permit(*CAMPOS).to_h
    resposta = api.cadastrar_eleitor(dados)

    if resposta.ok?
      iniciar_sessao(resposta.corpo)
      redirect_to urna_path, notice: "Cadastro realizado com sucesso! Agora você já pode votar."
    else
      renderizar CadastroPage, status: :unprocessable_content,
                 erros: resposta.erros, valores: dados.except("password", "password_confirmation")
    end
  end
end
