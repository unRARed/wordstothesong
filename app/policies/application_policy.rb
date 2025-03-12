# frozen_string_literal: true

class ApplicationPolicy
  include Pundit::Before

  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  before :check_admin

  def index? = false
  def show? = false
  def create? = false
  def new? = false
  def update? =  false
  def edit? = false
  def destroy? = false

  # Rails Admin Actions
  def dashboard? = false
  def export? = false
  def bulk_delete? = false
  def delete? = false
  def show_in_app? = false
  # def history_index? = false
  # def history_show? = false

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      unless user&.is_admin?
        raise(
          Pundit::NotAuthorizedError,
          "I don't think you're allowed to do that."
        )
      end

      scope.all
    end

    private

    attr_reader :user, :scope
  end

private

  def check_admin
    allow! if user&.is_admin?
  end
end
