Rails.application.routes.draw do
  mount SpectatorSport::Engine => "/spectator_sport"
  mount SpectatorSport::Dashboard::Engine => "/spectator_sport_dashboard"

  root to: "examples#index"

  resources :examples, only: [ :index, :show, :new, :create ] do
    collection do
      get :error
      get :stopped
      get :opt_in_marked
      get :opt_in_unmarked
    end
  end
end
