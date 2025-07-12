# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", :as => :rails_health_check

  scope :users, controller: :users do
    get  :new, as: :new_users
    post :create, as: :create_users
    match :login, to: "users#login", via: %i[get post], as: :login_users
  end

  get "/dashboard", to: "dashboard#show", as: :dashboard
  get "participation_rules/:organization_id", to: "users#show", defaults: {format: :json}

  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # root "posts#index"
end
