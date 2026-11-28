class ResultadosController < ApplicationController
  def index
    renderizar ResultadosPage, resultado: api.resultados.corpo
  end
end
