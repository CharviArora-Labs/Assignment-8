require "sidekiq/web"

Rails.application.routes.draw do
  mount Sidekiq::Web => "/sidekiq"

  resources :appointments, only: [ :create ] do
    member do
      patch :cancel
    end
  end
end
