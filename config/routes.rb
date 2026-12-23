Refinery::Core::Engine.routes.draw do
  namespace :plandalf, path: '' do
    namespace :admin, path: Refinery::Core.backend_route do
      resource :settings, path: 'plandalf', only: %i[show update]
    end
  end
end
