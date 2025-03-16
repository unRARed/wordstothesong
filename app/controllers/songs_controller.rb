class SongsController < ApplicationController
  # This is not ideal longer term
  skip_before_action :verify_authenticity_token,
    only: [ :generate, :search_and_generate ]
  skip_before_action :require_authentication, only: [
    :search_and_generate, :generate, :exist, :index, :show
  ]
  skip_after_action :verify_pundit_authorization,
    only: [ :generate, :exist, :index, :search_and_generate ]

  before_action :set_song, only: [
    :show, :edit, :update, :destroy,
    :add_user, :start, :look
  ]
  before_action -> { set_meta_tags @song }, only: [ :show ]

  layout "song"

  def index
    @search = Song.ransack(params[:search])
    @songs = @search.
      result(distinct: true).
      page(params[:page]).
      truncated
  end

  def new
    @song = Song.new
    authorize @song
  end

  def create
    @song = Song.new
    authorize @song
    @song.user = Current.user
    @song.save!
    @song.users << @song.user
    redirect_to @song, notice: "Song created!"
  rescue ActiveRecord::RecordInvalid
    render :new
  end

  def generate
    respond_to do |format|
      format.json do
        song = Song.find_by(
          artist_id: song_params[:artist_id],
          name: song_params[:name]
        )
        if song.present?
          message = "found"
        else
          song = Song.new(
            song_params.merge(user: User.first)
          )
          song.save!
          message = "generated"
        end
        render json: { id: song.id, message: message },
          status: 200
      rescue StandardError => e
        render json: { message: e }, status: 400
      end
    end
  end

  def exist
    respond_to do |format|
      format.json do
        song = Song.find_by!(
          artist_id: song_params[:artist_id],
          name: song_params[:name]
        )
        render json: { id: song.id, message: "found" }
      rescue StandardError => e
        render json: { message: e }, status: 400
      end
    end
  end

  def search_and_generate
    #Song.generate_from_local(params)
    service_result = TranscriptionService.call(
      name: params[:name],
      artist_name: params[:artist_name],
      user_id: params[:user_id]
    )
    render :ok, json: service_result.payload if service_result.is_success?
  end

  def add_user
    @song = Song.find_by(slug: params[:slug])
    authorize @song
    user = Current.user.friends.find(params[:user_id])
    @song.users << user
    redirect_to @song, notice: "Player added to song."
  rescue StandardError => e
    Rails.logger.tagged(controller_name, action_name) do |logger|
      logger.error e.message
    end
    redirect_to @song, alert: "Something went wrong."
  end

  def start
    @song.start
    redirect_to @song, notice: "Song started!"
  rescue StandardError => e
    redirect_to @song, alert: "Song could not be started: #{e.message}"
  end

  def edit
    @presenter = Presenter.new(
      record: @song,
      collection: @song.users,
      data: { friends: Current.user.friends - @song.users }
    )
  end

  def show; end
  def update; end
  def destroy; end

  # Look at a card...
  # essentially the card-show action
  def look
    @card = Cards::Card.find(params[:card_identifier])
  end

private

  def song_params
    params.
      require(:song).
      permit(
        :name,
        :artist_id,
        lines_attributes: [ :user_id, :content ]
      )
  end

  def set_song
    @song = Song.find_by(slug: params[:slug])
    authorize @song
  end

  def suggestion_params
    params.require(:suggestion).permit(
      :kind, :song_name, :artist_name
    )
  end
end
