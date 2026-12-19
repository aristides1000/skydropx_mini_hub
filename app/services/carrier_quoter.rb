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
    # Simulación de llamada HTTP con timeout real usando Faraday
    conn = Faraday.new { |f| f.options.timeout = 2 }
    { carrier: carrier, price: (@weight_kg * 50).round(2), currency: "MXN" }
  rescue Faraday::TimeoutError, Faraday::ConnectionFailed
    nil # Si una paquetería cae, las demás siguen respondiendo
  end
end
