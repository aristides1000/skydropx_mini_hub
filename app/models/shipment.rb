class Shipment < ApplicationRecord
  has_many :webhook_events, dependent: :destroy

  validates :tracking_number, presence: true, uniqueness: true
end
