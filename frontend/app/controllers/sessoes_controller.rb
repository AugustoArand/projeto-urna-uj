class SessoesController < ApplicationController
  def new
    return redirect_to urna_path if session[:token].present?

    renderizar LoginPage
  end

  def create
    resposta = api.login(cpf: params[:cpf].to_s, password: params[:password].to_s)

    if resposta.ok?
      iniciar_sessao(resposta.corpo)
      redirect_to urna_path
    else
      renderizar LoginPage, status: :unprocessable_content, erros: resposta.erros, cpf: params[:cpf]
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Você saiu."
  end
end
