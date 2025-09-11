Rails.application.routes.draw do
  get "dashboard/index"
  resources :boards do
    member do
      post :prioritize, to: "cards#prioritize"
      get :import, to: "boards#import"
      post :import, to: "boards#create_import"
      post :generate_invoice, to: "boards#generate_invoice"
      post :create_from_template
      post :create_from_custom_template
      post :generate_client_update
      post :suggest_project_timeline
      post :health_check
      post :smart_issue_sync
    end
    resources :invoices, only: [:show] do
      member do
        get :download
      end
    end
    resources :lists do
      member do
        post :move
      end
      resources :cards do
        member do
          post :move
          post :suggest
          post :analyze
          post :suggest_subtasks
          post :suggest_due_date
          post :apply_suggested_due_date
        end
      end
    end
  end
  devise_for :users
  resource :user, only: [:edit, :update]
  
  # Demo data for development
  post '/demo_data', to: 'demo#create_demo_data'
  resource :settings, only: [:show, :update]
  get "dashboard", to: "dashboard#index"
  get "onboarding", to: "onboarding#show"
  post "onboarding/complete", to: "onboarding#complete", as: :complete_onboarding
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root to: "boards#index"
end
