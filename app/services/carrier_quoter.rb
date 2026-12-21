require "set"
require "faraday"

class CarrierQuoter
  BLOCKED_ZIPS = Set.new(%w[00000 99999 12345]).freeze
  CARRIERS = %w[dhl fedex estafeta].freeze

  def initialize(zip_code:, weight_kg:)
    @zip_code = zip_code
    @weight_kg = weight_kg
  end

  def call
    return { error: "Código postal bloqueado", rates: [] } if BLOCKED_ZIPS.include?(@zip_code)

    # Fan-out: un hilo por cada paquetería en paralelo
    threads = CARRIERS.map do |carrier|
      Thread.new { fetch_rate(carrier) }
    end

    # Fan-in: esperar a que todos terminen y recoger resultados
    { rates: threads.map(&:value).compact }
  end

  private

  def fetch_rate(carrier)
    conn = Faraday.new(url: "https://api.#{carrier}.example.com") do |f|
      f.options.timeout = 2
    end

    response = conn.post("/rates") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = { zip_code: @zip_code, weight_kg: @weight_kg }.to_json
    end

    return nil unless response.success?

    data = JSON.parse(response.body)
    { carrier: carrier, price: data["price"], currency: data["currency"] }
  rescue Faraday::TimeoutError, Faraday::ConnectionFailed, JSON::ParserError
    nil
  end
end
