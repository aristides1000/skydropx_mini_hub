class WebhookEvent < ApplicationRecord
  belongs_to :shipment

  validates :event_id, presence: true, uniqueness: true
end
