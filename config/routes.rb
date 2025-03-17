Rails.application.routes.draw do
  devise_for :users, path: "", path_names: {
    sign_in: "login",
    sign_out: "logout",
    registration: "signup"
  },
  controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations"
  }

  resources :accounts, param: :account_number, only: [ :index, :show ] do
    collection do
      post :refresh
    end
  end

  namespace :banks do
    post "accounts"
  end

  resources :transactions, only: [ :index ] do
    collection do
      post :refresh
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
