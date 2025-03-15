class ArtistsController < ApplicationController
  # This is not ideal longer term
  skip_before_action :verify_authenticity_token,
    only: :generate
  skip_before_action :require_authentication,
    only: :generate
  skip_after_action :verify_pundit_authorization,
    only: :generate

  # POST /artists/generate (body)
  #  @body { artist: { name: "Artist Name" } }
  #
  def generate
    respond_to do |format|
      format.json do
        artist = Artist.find_by(name: artist_params[:name])
        if artist.present?
          message = "found"
        elsif (artist = Artist.create!(artist_params.merge(user: User.first)))
          message = "generated"
        end
        render json: { id: artist.id, message: message }
      rescue StandardError => e
        render json: { message: e }
      end
    end
  end

private

  def artist_params
    params.require(:artist).permit(:name)
  end
end
