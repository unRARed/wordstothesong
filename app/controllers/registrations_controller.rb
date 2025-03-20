class RegistrationsController < ApplicationController
  allow_unauthenticated_access

  def new
    authorize :registration, :new?

    @user = User.new
  end

  def create
    authorize :registration, :create?

    @user = User.new(user_params)

    if @user.save!
      start_new_session_for(@user)
      UserMailer.verify_email_address(Current.user).deliver_later
      redirect_to root_path,
        notice: "Please verify your email address to " \
          "activate your account. Thanks!"
    else
      flash[:alert] = "Failed to sign up"
      render :new, status: :unprocessable_entity
    end
  end

private

  def user_params
    params.expect(
      user: [
        :email_address,
        :password,
        :password_confirmation
      ]
    )
  end
end
