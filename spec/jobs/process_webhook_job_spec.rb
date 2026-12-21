require "rails_helper"

RSpec.describe ProcessWebhookJob, type: :job do
  it "updates the shipment status and remains idempotent on retries" do
    shipment = Shipment.create!(tracking_number: "TRK-1001", status: "pending")
    event = WebhookEvent.create!(
      shipment: shipment,
      event_id: "evt-1001",
      event_type: "tracking.updated",
      payload: { "status" => "delivered" }
    )

    # Primera ejecución: debe actualizar el estado en la base de datos
    described_class.perform_now(event.id)
    expect(shipment.reload.status).to eq("delivered")

    # Segunda ejecución (reintento): no falla y mantiene el mismo estado
    expect { described_class.perform_now(event.id) }.not_to raise_error
    expect(shipment.reload.status).to eq("delivered")
  end
end
