Rails.application.routes.draw do
  devise_for :users

  resources :listings
  resources :categories
  resources :favorites, only: %i[index create destroy]

  get "up", to: "rails/health#show", as: :rails_health_check

  root "listings#index"
end
