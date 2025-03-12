class AdminPolicy < ApplicationPolicy
  def dashboard? = true
end
