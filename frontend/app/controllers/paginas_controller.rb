class PaginasController < ApplicationController
  def inicio
    renderizar InicioPage
  end

  def video
    renderizar VideoPage
  end
end
