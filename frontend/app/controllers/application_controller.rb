class ApplicationController < ActionController::Base
  rescue_from BackendApi::Indisponivel do
    renderizar ErroPage, status: :service_unavailable,
               mensagem: "O serviço de votação está indisponível no momento. Tente novamente em instantes."
  end

  private

  def api
    @api ||= Rails.configuration.x.backend_api.constantize.new(token: session[:token])
  end

  # Renderiza uma página construída com Nokogiri (ver app/pages).
  def renderizar(classe_pagina, status: :ok, **dados)
    pagina = classe_pagina.new(
      csrf_token: form_authenticity_token,
      flash: flash.to_hash,
      eleitor_nome: session[:eleitor_nome],
      **dados
    )
    render html: pagina.to_html.html_safe, status: status
  end

  def iniciar_sessao(corpo)
    reset_session
    session[:token] = corpo["token"]
    session[:eleitor_nome] = corpo.dig("eleitor", "nome")
  end

  def exigir_login!
    return if session[:token].present?

    redirect_to entrar_path, alert: "Faça seu cadastro ou entre com seu CPF para votar."
  end

  def expirar_sessao!
    reset_session
    redirect_to entrar_path, alert: "Sua sessão expirou. Entre novamente."
  end
end
