Rails.application.routes.draw do
  # Rails 8 Authentication 라우트
  resource :session
  resources :passwords, param: :token
  
  # 메인 라우트
  root "home#index"
  
  # 사전예약
  resources :early_accesses, only: [:create]
  
  # 데모 채팅
  resources :demo, only: [:index, :create] do
    collection do
      post :quick_response
    end
  end
  
  # 관리자 영역
  namespace :admin do
    resources :dashboard, only: [:index]
    root "dashboard#index"
  end
  
  # Health check endpoint
  get "up" => "rails/health#show", as: :rails_health_check
  
  # PWA 관련 라우트
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
