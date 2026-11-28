module Api
  class VotosController < ApplicationController
    before_action :autenticar_eleitor!

    # POST /api/votos — { numero: "13" } ou { branco: true }
    def create
      branco = ActiveModel::Type::Boolean.new.cast(params[:branco])
      if !branco && params[:numero].blank?
        return render json: { erro: "Informe o número do candidato ou vote em branco" }, status: :bad_request
      end

      voto = Voto.registrar!(eleitor: eleitor_atual, numero: params[:numero], branco: branco)
      render json: { mensagem: "Voto registrado com sucesso", tipo: voto.tipo }, status: :created
    rescue Voto::EleitorJaVotou
      render json: { erro: "Este eleitor já votou" }, status: :conflict
    end
  end
end
