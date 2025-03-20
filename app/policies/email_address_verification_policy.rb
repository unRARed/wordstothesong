class EmailAddressVerificationPolicy < ApplicationPolicy
  def show? = user == Current.user
  def resend? = show?

  class Scope < ApplicationPolicy::Scope
    # NOTE: Be explicit about which records you allow access to!
    def resolve
      scope.all
    end
  end
end
