RailsAdmin.config do |config|
  config.parent_controller = "ApplicationController"
end
RailsAdmin.config do |config|
  def current_user = Current.user

  config.asset_source = :importmap

  config.main_app_name = proc do |controller|
    app_name_parts = []
    app_name_parts << "Words to the Song"
    if (model_name = controller.params[:model_name])
      app_name_parts << "→ " \
        "#{model_name&.pluralize&.humanize&.titleize}"
    end
    app_name_parts
  end

  ### Popular gems integration

  config.authenticate_with do
    unless current_user.present?
      redirect_to main_app.new_session_path
    end
  end
  config.current_user_method(&:current_user)

  ## == CancanCan ==
  # config.authorize_with :cancancan

  ## == Pundit ==
  config.authorize_with :pundit

  ## == PaperTrail ==
  # config.audit_with :paper_trail, 'User', 'PaperTrail::Version' # PaperTrail >= 3.0.0

  ### More at https://github.com/railsadminteam/rails_admin/wiki/Base-configuration

  ## == Gravatar integration ==
  ## To disable Gravatar integration in Navigation Bar set to false
  # config.show_gravatar = true

  config.actions do
    dashboard                     # mandatory
    index                         # mandatory
    new
    export
    bulk_delete
    edit
    delete
    show_in_app

    ## With an audit adapter, you can add:
    # history_index
    # history_show
  end
end
