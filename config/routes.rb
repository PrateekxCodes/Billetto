Rails.application.routes.draw do
  resources :events, only: [ :index, :show ] do
    resources :votes, only: [ :create ]
  end

  root "events#index"
  get "up" => "rails/health#show", as: :rails_health_check
end
