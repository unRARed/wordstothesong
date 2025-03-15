class SuggestionsController < ApplicationController
  skip_before_action :require_authentication

  def new
    @suggestion = Suggestion.new
    authorize @suggestion
  end

  def create
    @suggestion = Suggestion.new(suggestion_params)
    authorize @suggestion

    @suggestion.user =
      Current.user || User.where(is_admin: true)&.first
    @suggestion.save!

    redirect_to songs_path, notice: "Suggestion received. " \
      "Try search again in a few minutes!"
  rescue ActiveRecord::RecordInvalid => e
    redirect_back(fallback_location: songs_path,
      alert: "Couldn't create suggestion. Please try again.")
  end

  def generate
    @suggestion = Suggestion.new
    authorize @suggestion

    @suggestion.kind = "generate"

    render :new
  end

private

  def suggestion_params
    params.require(:suggestion).permit(
      :kind, :song_name, :artist_name
    )
  end
end
