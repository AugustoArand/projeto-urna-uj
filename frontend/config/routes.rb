Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "paginas#inicio"

  get "cadastro" => "cadastros#new"
  post "cadastro" => "cadastros#create"

  get "entrar" => "sessoes#new"
  post "entrar" => "sessoes#create"
  delete "sair" => "sessoes#destroy"

  get "urna" => "urna#show"
  post "urna" => "urna#create"
  get "urna/fim" => "urna#fim"

  get "resultados" => "resultados#index"

  get "video" => "paginas#video", as: :video
end
