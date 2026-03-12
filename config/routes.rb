Rails.application.routes.draw do
  post "/register", to: "sessions#register"
  post "/login", to: "sessions#login"

  resources :tasks, only: [:index, :show, :create, :destroy]
end