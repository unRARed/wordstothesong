class StaticController < ApplicationController
  allow_unauthenticated_access

  skip_after_action :verify_pundit_authorization

  def index
  end
end
