require "rails_helper"

RSpec.describe Shipment, type: :model do
  it "is valid with a unique tracking_number" do
    shipment = described_class.new(tracking_number: "TRK-2001", status: "pending")
    expect(shipment).to be_valid
  end

  it "is invalid with a duplicate tracking_number" do
    described_class.create!(tracking_number: "TRK-2001", status: "pending")
    duplicate = described_class.new(tracking_number: "TRK-2001", status: "pending")

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:tracking_number]).to be_present
  end
end
