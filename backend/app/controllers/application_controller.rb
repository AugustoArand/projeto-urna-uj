class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render json: { erro: "Registro não encontrado" }, status: :not_found
  end

  rescue_from ActionController::ParameterMissing do |e|
    render json: { erro: "Parâmetro obrigatório ausente: #{e.param}" }, status: :bad_request
  end

  private

  def eleitor_atual
    @eleitor_atual ||= begin
      token = request.authorization.to_s.delete_prefix("Bearer ").strip
      Eleitor.find_by_token_for(:autenticacao, token) if token.present?
    end
  end

  def autenticar_eleitor!
    return if eleitor_atual

    render json: { erro: "Sessão inválida ou expirada. Faça login novamente." }, status: :unauthorized
  end

  def resposta_com_token(eleitor, status: :ok)
    render json: { token: eleitor.generate_token_for(:autenticacao), eleitor: eleitor }, status: status
  end
end
