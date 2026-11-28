module Api
  class EleitoresController < ApplicationController
    before_action :autenticar_eleitor!, only: :show

    # POST /api/eleitores — cadastro do eleitor
    def create
      eleitor = Eleitor.new(eleitor_params)

      if eleitor.save
        resposta_com_token(eleitor, status: :created)
      else
        render json: { erros: eleitor.errors.full_messages }, status: :unprocessable_content
      end
    end

    # GET /api/eleitor — dados do eleitor autenticado
    def show
      render json: { eleitor: eleitor_atual }
    end

    private

    def eleitor_params
      params.require(:eleitor).permit(:nome, :cpf, :titulo_eleitor, :data_nascimento, :password, :password_confirmation)
    end
  end
end
