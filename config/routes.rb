Rails.application.routes.draw do
  devise_for :users

  root "home#index"

  # Dashboard for logged-in users
  get 'dashboard', to: 'dashboard#index', as: :dashboard

  # Lantern creation wizard
  resources :lanterns, only: [:new, :create, :show] do
    member do
      get :wizard
      patch :update_wizard
    end
  end

  # Memorial management (full CRUD for owners)
  resources :memorials do
    member do
      get :transcripts
      get :contributors_list
      get :share_links
      post :create_link
      delete :deactivate_link
      get :settings
      patch :update_settings
      post :generate_biography
      get :export_data
    end
    
    resources :biographies, only: [:show, :create] do
      member do
        get :preview
        get :download_pdf
        post :regenerate
      end
    end
    
    resources :memories, only: [:index, :show, :update, :destroy] do
      member do
        patch :save_edits
        post :revert
      end
    end
  end

  # Public contribution routes (via invite link)
  scope :c do
    get ':token', to: 'contribute#show', as: :contribute
    post ':token/start', to: 'contribute#start', as: :contribute_start
    get ':token/record', to: 'contribute#record', as: :contribute_record
    post ':token/upload', to: 'contribute#upload', as: :contribute_upload
    get ':token/thank_you', to: 'contribute#thank_you', as: :contribute_thank_you
  end

  # Account settings
  resource :account, only: [:show, :update] do
    get :settings
    delete :destroy_account
  end

  # Health check
  get 'up' => 'rails/health#show', as: :rails_health_check
end
