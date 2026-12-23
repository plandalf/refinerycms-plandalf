module Refinery
  module Plandalf
    module Admin
      class SettingsController < Refinery::AdminController
        protect_from_forgery with: :exception
        before_action :require_administrator

        def show
          @settings = Setting.current
        end

        def update
          show
          if @settings.update(params.require(:shop).permit(:host, :mode, :every))
            redirect_to refinery.plandalf_admin_settings_path, notice: 'Plandalf settings saved.'
          else
            render :show, status: 422
          end
        end

        private

        def require_administrator
          user = current_refinery_user
          head :forbidden unless user && !user.is_a?(Refinery::Core::NilUser) && user.respond_to?(:has_role?) && user.has_role?(:superuser)
        end
      end
    end
  end
end
