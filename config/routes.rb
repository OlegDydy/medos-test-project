Rails.application.routes.draw do
  devise_for :admins, path: "admin", controllers: { sessions: "admins/sessions" }, defaults: { format: :json }
  devise_for :users, path: "api/v1",
    controllers: { sessions: "users/sessions" },
    defaults: { format: :json }

  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  # root "posts#index"
  get "up" => "rails/health#show", as: :rails_health_check

  authenticated :admin do
    scope "/admin", module: "admins" do
      resources :users, only: %i[index show create update destroy]
    end
  end

  authenticated :user do
    scope "/api/v1", module: "api/v1" do
      get "tasks/calendar", to: "tasks#calendar"
      resources :tasks, only: %i[index show create update destroy]
      resources :master_tasks, only: %i[index show create update]

      get :tags, to: "tags#index"
    end
  end
end
