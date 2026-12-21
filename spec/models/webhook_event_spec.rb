require "rails_helper"

RSpec.describe WebhookEvent, type: :model do
  it "is invalid with a duplicate event_id" do
    shipment = Shipment.create!(tracking_number: "TRK-3001", status: "pending")
    described_class.create!(
      shipment: shipment,
      event_id: "evt-dup-1",
      event_type: "tracking.updated",
      payload: { "status" => "in_transit" }
    )

    duplicate = described_class.new(
      shipment: shipment,
      event_id: "evt-dup-1",
      event_type: "tracking.updated",
      payload: { "status" => "delivered" }
    )

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:event_id]).to be_present
  end
end
