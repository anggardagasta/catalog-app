Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  root "dashboard/sessions#new"

  # Authentication routes
  get 'login', to: 'dashboard/sessions#new'
  post 'login', to: 'dashboard/sessions#create'
  delete 'logout', to: 'dashboard/sessions#destroy'

  # API Routes
  namespace :api do
    namespace :v1 do
      # Authentication
      post 'auth/login', to: 'auth#login'
      post 'auth/refresh', to: 'auth#refresh'
      delete 'auth/logout', to: 'auth#logout'
      
      # Categories API
      resources :categories, except: [:new, :edit]
      
      # Products API  
      resources :products, except: [:new, :edit]
    end
  end

  # Dashboard Routes (HTML)
  namespace :dashboard do
    resources :categories
    resources :products
  end

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
