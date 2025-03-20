class EmailAddressVerificationsController < ApplicationController
  def show
    authorize :email_address_verification, :show?

    @user = User.
      find_by_email_address_verification_token(params[:token])

    @user.verify
    redirect_to songs_path,
      notice: "Email address verified. Thanks!"
  rescue StandardError
    redirect_to songs_path, alert: "Email address " \
      "verification failed. Please try again."
  end

  def resend
    authorize :email_address_verification, :resend?

    UserMailer.verify_email_address(Current.user).deliver_later
    redirect_to songs_path,
      notice: "Verification email sent. Please check your inbox."
  end
end
