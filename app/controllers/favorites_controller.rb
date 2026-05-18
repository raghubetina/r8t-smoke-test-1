class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def index
    @favorites = current_user.favorites.includes(listing: %i[user category])
  end

  def create
    favorite = current_user.favorites.find_or_initialize_by(listing_id: params[:listing_id])
    favorite.save
    redirect_back fallback_location: listings_path, notice: "Added to favorites."
  end

  def destroy
    favorite = current_user.favorites.find(params[:id])
    favorite.destroy!
    redirect_back fallback_location: listings_path, notice: "Removed from favorites.", status: :see_other
  end
end
