module Api
  module V1
    class QuotesController < ApplicationController
      def create
        result = CarrierQuoter.new(
          zip_code: params[:zip_code].to_s,
          weight_kg: params[:weight_kg].to_f
        ).call

        if result[:error]
          render json: result, status: :unprocessable_entity
        else
          render json: result, status: :ok
        end
      end
    end
  end
end
