module Api
  module V1
    class ShipmentsController < ApplicationController
      def index
        shipments = Shipment.includes(:webhook_events).order(created_at: :desc).limit(20)

        render json: shipments.map { |s| serialize(s) }, status: :ok
      end

      def show
        shipment = Shipment.includes(:webhook_events).find(params[:id])

        render json: serialize(shipment), status: :ok
      end

      private

      def serialize(shipment)
        {
          id: shipment.id,
          tracking_number: shipment.tracking_number,
          status: shipment.status,
          events_count: shipment.webhook_events.size
        }
      end
    end
  end
end
