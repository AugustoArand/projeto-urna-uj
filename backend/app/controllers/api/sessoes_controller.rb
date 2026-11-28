module Api
  class SessoesController < ApplicationController
    # POST /api/sessao — login com CPF e senha
    def create
      cpf = params.require(:cpf).to_s.gsub(/\D/, "")
      eleitor = Eleitor.find_by(cpf: cpf)&.authenticate(params.require(:password))

      if eleitor
        resposta_com_token(eleitor)
      else
        render json: { erro: "CPF ou senha incorretos" }, status: :unauthorized
      end
    end
  end
end
