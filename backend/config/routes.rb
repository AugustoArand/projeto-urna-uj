Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    resources :eleitores, only: :create
    resource :eleitor, only: :show
    resource :sessao, only: :create
    resources :candidatos, only: :index
    resources :votos, only: :create
    resources :resultados, only: :index
  end
end
