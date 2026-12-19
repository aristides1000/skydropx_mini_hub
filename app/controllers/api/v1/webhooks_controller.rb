module Api
  module V1
    class WebhooksController < ApplicationController
      before_action :verify_hmac_signature

      def tracking
        shipment = Shipment.find_by!(tracking_number: params[:tracking_number])

        WebhookEvent.create!(
          shipment: shipment,
          event_id: params[:event_id],
          event_type: params[:event_type],
          payload: params.to_unsafe_h
        )

        ProcessWebhookJob.perform_later(webhook_event.id)
        head :accepted # 202 Accepted: recibido y encolado para proceso asíncrono

        head :ok
      rescue ActiveRecord::RecordNotUnique
        head :ok
      end

      private

      def verify_hmac_signature
        secret = ENV.fetch("WEBHOOK_SECRET", "dev_secret")
        signature = request.headers["X-Webhook-Signature"].to_s
        computed = OpenSSL::HMAC.hexdigest("SHA256", secret, request.raw_post)

        unless ActiveSupport::SecurityUtils.secure_compare(computed, signature)
          render json: { error: "Invalid signature" }, status: :unauthorized
        end
      end
    end
  end
end
