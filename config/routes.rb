Rails.application.routes.draw do
  devise_for :admins, path: "admin", controllers: { sessions: "admins/sessions" }, defaults: { format: :json }
  devise_for :users, path: "api/v1",
    controllers: { sessions: "users/sessions" },
    defaults: { format: :json }

  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  # Defines the root path route ("/")
  # root "posts#index"
  get "up" => "rails/health#show", as: :rails_health_check

  # devise_scope :admin do
  #   # /admin/api/v1/ endpoints
  # end
end
