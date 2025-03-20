require 'rails_helper'

RSpec.describe AccountsController, type: :controller do
  describe "POST #refresh" do
    context "when fetching accounts is successful" do
      login_user

      let(:accounts_data) do
        [
          {
            account_number: "40849c59eb179a96bf93",
            account_type: "USD Account",
            currency: "USD",
            current_balance: 500.0,
            available_balance: 480.0
          },
          {
            account_number: "3329a98ecaabbac901ec",
            account_type: "EUR Account",
            currency: "EUR",
            current_balance: 1000.0,
            available_balance: 980.0
          }
        ]
      end

      before do
        allow_any_instance_of(AccountsScrapperService).to receive(:fetch).and_return(accounts_data)
      end

      it "returns a successful response with account data" do
        post :refresh

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)).to eq(accounts_data.as_json)
      end
    end

    context "when parsing accounts fails" do
      login_user

      before do
        allow_any_instance_of(AccountsScrapperService).to receive(:fetch).and_raise(StandardError, "some standard error")
      end

      it "returns a standard error response" do
        post :refresh

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to eq({ "error" => "some standard error" })
      end
    end

    context "when fetching accounts from API fails" do
      login_user

      before do
        allow_any_instance_of(BankLoginService).to receive(:login).and_raise(HTTParty::Error, "some API error")
      end

      it "returns a HTTParty error response" do
        post :refresh

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to eq({ "error" => "some API error" })
      end
    end
  end

  describe "GET #index" do
    context "when user has accounts" do
      let(:user) { create(:user) }
      let!(:accounts) { create_list(:account, 3, user: user) }

      it "returns a list of accounts" do
        sign_in user
        get :index

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.size).to eq(3)
        expect(json_response.first).to have_key("account_number")
        expect(json_response.first).to have_key("account_type")
      end
    end

    context "when user has no accounts" do
      login_user

      it "returns an accounts not found error message" do
        get :index
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)).to eq({ "error" => "Accounts not found" })
      end
    end
  end

  describe "GET #show" do
    context "when user has the requested account" do
      let(:user) { create(:user) }
      let!(:account) { create(:account, user: user) }

      it "returns the requested account data" do
        sign_in user
        get :show, params: { account_number: account.account_number }

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response["account_number"]).to eq(account.account_number)
      end
    end

    context "when user doesn't has the requested account" do
      login_user

      it "returns an account not found error message" do
        get :show, params: { account_number:  "549c26ab141d3ff07769" }

        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)).to eq({ "error" => "Account not found" })
      end
    end
  end
end
