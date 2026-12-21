require "rails_helper"

RSpec.describe CarrierQuoter do
  describe "#call" do
    it "returns an error for a blocked zip code" do
      result = described_class.new(zip_code: "00000", weight_kg: 2).call

      expect(result[:error]).to eq("Código postal bloqueado")
      expect(result[:rates]).to eq([])
    end

    it "returns rates from available carriers using WebMock" do
      %w[dhl fedex estafeta].each do |carrier|
        stub_request(:post, "https://api.#{carrier}.example.com/rates")
          .to_return(
            status: 200,
            body: { price: 100.0, currency: "MXN" }.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      result = described_class.new(zip_code: "06600", weight_kg: 2).call

      expect(result[:error]).to be_nil
      expect(result[:rates].count).to eq(3)
    end
  end
end
