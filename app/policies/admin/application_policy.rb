class Admin::ApplicationPolicy < ApplicationPolicy
  def dashboard? = true
end
