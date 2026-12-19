class ProcessWebhookJob < ApplicationJob
  queue_as :default

  def perform(webhook_event_id)
    event = WebhookEvent.includes(:shipment).find(webhook_event_id)
    new_status = event.payload["status"]

    return if new_status.blank? || event.shipment.status == new_status

    event.shipment.update!(status: new_status)
  end
end
