Rails.application.routes.draw do
  mount RailsAdmin::Engine => '/bham', as: 'rails_admin'
  resource :session
  resources :passwords, param: :token
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "songs#index"
  get "about", to: "static#about"

  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"

  resources(
    :email_address_verifications,
    only: [ :show ], param: :token
  ) do
    collection do
      post "resend"
    end
  end

  resources :artists, param: :slug, only: [] do
    collection do
      # remote host
      post "generate"
    end
  end

  resources :songs, param: :slug do
    member do
      post "add_user"
      patch "start"
      get "look"
    end
    collection do
      get "exist"

      # remote host
      post "generate"
      post "search_and_generate"
    end
  end

  resources :suggestions, only: %i[new create] do
    collection do
      get "generate"
    end
  end

  resources :friendships, except: %i[edit update] do
    member do
      post "accept"
      post "reject"
    end
  end

  base_sitemap_url = "https://unrared-storage." \
    "fly.storage.tigris.dev/sitemaps"
  get "sitemap.xml",
    to: redirect("#{base_sitemap_url}/sitemap.xml")
  get "sitemap:number.xml",
    to: redirect("#{base_sitemap_url}/sitemap%{number}.xml")
end
