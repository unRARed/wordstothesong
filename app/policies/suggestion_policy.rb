class SuggestionPolicy < ApplicationPolicy
  def new? = true
  def create? = true
  def generate? = true

  # TODO: Requre user to be logged in to suggest
  # def new? = user.present?
  # def create? = new?
  # def generate? = new?

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.all
  end
end
