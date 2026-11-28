module Api
  class CandidatosController < ApplicationController
    # GET /api/candidatos
    def index
      render json: { cargo: "Presidente", candidatos: Candidato.order(:numero) }
    end
  end
end
