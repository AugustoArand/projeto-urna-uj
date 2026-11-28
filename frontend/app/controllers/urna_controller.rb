class UrnaController < ApplicationController
  before_action :exigir_login!

  def show
    eleitor = carregar_eleitor or return
    return redirect_to urna_fim_path if eleitor["votou"]

    dados = api.candidatos.corpo
    renderizar UrnaPage, eleitor: eleitor, cargo: dados["cargo"], candidatos: dados["candidatos"] || []
  end

  def create
    resposta = api.votar(numero: params[:numero].presence, branco: params[:branco] == "true")

    if resposta.ok?
      redirect_to urna_fim_path
    elsif resposta.conflito?
      redirect_to urna_fim_path, alert: "Seu voto já havia sido registrado anteriormente."
    elsif resposta.nao_autorizado?
      expirar_sessao!
    else
      redirect_to urna_path, alert: resposta.erros.to_sentence
    end
  end

  def fim
    eleitor = carregar_eleitor or return
    return redirect_to urna_path unless eleitor["votou"]

    renderizar FimPage, eleitor: eleitor
  end

  private

  def carregar_eleitor
    resposta = api.eleitor
    return resposta.corpo["eleitor"] if resposta.ok?

    expirar_sessao!
    nil
  end
end
