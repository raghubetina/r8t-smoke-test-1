# == Schema Information
#
# Table name: listings
#
#  id          :bigint           not null, primary key
#  description :text
#  price       :decimal(, )
#  status      :string
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  category_id :bigint
#  user_id     :bigint
#
# Indexes
#
#  index_listings_on_category_id  (category_id)
#  index_listings_on_user_id      (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (category_id => categories.id)
#  fk_rails_...  (user_id => users.id)
#
class Listing < ApplicationRecord
  STATUSES = %w[draft active sold archived].freeze

  belongs_to :user
  belongs_to :category
  has_many :favorites, dependent: :destroy

  validates :title, presence: true
  validates :price, numericality: {greater_than_or_equal_to: 0}, allow_nil: true
  validates :status, inclusion: {in: STATUSES}, allow_nil: true

  scope :published, -> { where(status: "active") }

  # Solid Cable: stream listing changes to anyone watching the global feed
  # on listings#index. Turbo will prepend the rendered partial on create
  # and remove/replace on destroy/update.
  after_create_commit -> {
    broadcast_prepend_to(:listings_feed, target: "listings_feed", partial: "listings/feed_item")
  }
  after_update_commit -> {
    broadcast_replace_to(:listings_feed, target: ActionView::RecordIdentifier.dom_id(self, :feed), partial: "listings/feed_item")
  }
  after_destroy_commit -> {
    broadcast_remove_to(:listings_feed, target: ActionView::RecordIdentifier.dom_id(self, :feed))
  }

  # Solid Queue: enqueue a contrived notification job whenever a listing is created.
  after_create_commit -> { NotifyNewListingJob.perform_later(id) }

  def self.ransackable_attributes(_auth_object = nil)
    %w[title description price status created_at category_id user_id]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[user category]
  end
end
