class FriendshipsController < ApplicationController
  before_action :set_friendship,
    only: %i[ destroy accept reject ]

  def index
    @presenter = Presenter.new(
      collection: Current.user.friends,
      data: { friend_requests: policy_scope(Friendship) }
    )
  end

  def new
  end

  def accept
    begin
      @friendship.update!(accepted_at: Time.current)

      redirect_back fallback_location: root_path,
        notice: "Friend request was accepted."
    rescue StandardError
      redirect_back fallback_location: root_path,
        error: "Something went wrong."
    end
  end

  def reject
    begin
      @friendship.update!(rejected_at: Time.current)

      redirect_back fallback_location: root_path,
        notice: "Friend request was rejected."
    rescue StandardError
      redirect_back fallback_location: root_path,
        error: "Something went wrong."
    end
  end

  def create
    begin
      @friendship = Current.user.friendships.build(
        friend: User.find_by(
          email_address: params[:email_address]
        )
      )
      authorize @friendship
      @friendship.save!
    ensure
      redirect_back fallback_location: root_path,
        notice: "Friend request was sent."
    end
  end

  def destroy
  end

private

  def set_friendship
    @friendship = Friendship.find(params[:id])
    authorize @friendship
  end
end
