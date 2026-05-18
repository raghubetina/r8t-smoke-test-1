# Contrived background job — exercises Solid Queue. Pretends to email
# interested buyers when a new listing goes live; in reality it just
# logs to the Rails logger.
class NotifyNewListingJob < ApplicationJob
  queue_as :default

  def perform(listing_id)
    listing = Listing.find_by(id: listing_id)
    return unless listing

    interested = User.where.not(id: listing.user_id).limit(10).pluck(:email)
    Rails.logger.info(
      "[NotifyNewListingJob] would email #{interested.size} users about ##{listing.id} '#{listing.title}'"
    )
  end
end
