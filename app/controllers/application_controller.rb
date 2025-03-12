class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization
  helper_method :current_user

  after_action :verify_pundit_authorization

  rescue_from Pundit::NotAuthorizedError do
    redirect_to main_app.root_path,
      alert: "I don't think you're allowed to do that."
  end

  def verify_pundit_authorization
    if action_name == "index"
      verify_policy_scoped
    else
      verify_authorized
    end
  end

  # Only allow modern browsers supporting
  #   webp images, web push, badges, import maps,
  #   CSS nesting, and CSS :has.
  allow_browser(versions: :modern) if Rails.env.production?

  def current_user = Current.user
end
