require "rails_helper"

RSpec.describe BankLoginService do
  let(:user) { create(:user) }
  let(:service) { described_class.new(user) }

  describe "#login" do
    let(:token) { "valid_token" }
    let(:cookies) { "_tesote_interview_session	9TYjYxnYEvlBd8VHeeVP3" }
    let(:login_url) { "#{Constants::BANK_URL + Constants::LOGIN_EP}" }

    before do
      allow(service).to receive(:fetch_bank_credentials).and_return([ token, cookies ])
      allow(HTTParty).to receive(:post).and_return(double(success?: true, headers: { "set-cookie" => cookies }))
    end

    it "logs in successfully and stores cookies" do
      expect(user).to receive(:update).with(bank_cookies: cookies)
      response = service.login
      expect(response).to be_truthy
    end

    context "when login request fails" do
      before do
        allow(HTTParty).to receive(:post).and_return(double(success?: false))
      end

      it "raises a login failed error" do
        expect { service.login }.to raise_error(HTTParty::Error, "The bank login request was not successful")
      end
    end
  end

  describe "#fetch_bank_credentials" do
    let(:response_body) do
      <<-HTML
        <html>
          <input type="hidden" name="authenticity_token" value="valid_token">
        </html>
      HTML
    end

    before do
      allow(HTTParty).to receive(:get).and_return(double(success?: true, body: response_body, headers: { "set-cookie" => "_tesote_interview_session	9TYjYxnYEvlBd8VHeeVP3" }))
    end

    it "retrieves the authenticity token and cookies" do
      token, cookies = service.send(:fetch_bank_credentials)
      expect(token).to eq("valid_token")
      expect(cookies).to eq("_tesote_interview_session	9TYjYxnYEvlBd8VHeeVP3")
    end

    context "when request to bank fails" do
      before do
        allow(HTTParty).to receive(:get).and_return(double(success?: false, code: 500))
      end

      it "raises a request failed error" do
        expect { service.send(:fetch_bank_credentials) }.to raise_error(HTTParty::Error, "Bank request failed with status: 500")
      end
    end

    context "when authenticity_token is missing" do
      let(:response_body) { "<html></html>" }

      it "raises an authenticity_token missing error" do
        expect { service.send(:fetch_bank_credentials) }.to raise_error(StandardError, "authenticity_token not found in response")
      end
    end
  end
end
