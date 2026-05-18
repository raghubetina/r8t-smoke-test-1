class ListingsController < ApplicationController
  before_action :authenticate_user!, except: %i[index show]
  before_action :set_listing, only: %i[show edit update destroy]
  before_action :authorize_owner!, only: %i[edit update destroy]

  def index
    @q = Listing.published.includes(:user, :category).ransack(params[:q])
    @listings = @q.result.page(params[:page]).per(20)
    @categories = Category.order(:name)
    # Solid Cache: cache the trending-category counts for 5 min.
    @trending = Rails.cache.fetch("trending_categories/v1", expires_in: 5.minutes) do
      Category.left_joins(:listings).group("categories.id", "categories.name")
        .order("count(listings.id) DESC")
        .limit(5)
        .pluck("categories.name", "count(listings.id)")
    end
  end

  def show
  end

  def new
    @listing = current_user.listings.build(status: "active")
  end

  def edit
  end

  def create
    @listing = current_user.listings.build(listing_params)

    if @listing.save
      redirect_to @listing, notice: "Listing was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @listing.update(listing_params)
      redirect_to @listing, notice: "Listing was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @listing.destroy!
    redirect_to listings_path, notice: "Listing was successfully destroyed.", status: :see_other
  end

  private

  def set_listing
    @listing = Listing.find(params[:id])
  end

  def authorize_owner!
    redirect_to listings_path, alert: "Not authorized." unless @listing.user_id == current_user.id
  end

  def listing_params
    params.require(:listing).permit(:title, :description, :price, :category_id, :status)
  end
end
