require 'rails_helper'

RSpec.describe TransactionsController, type: :controller do
  describe "POST #refresh" do
    context "when fetching transactions is successful" do
      let(:user) { create(:user) }
      let!(:account) { create(:account, user: user) }

      let(:transactions_data) do
        [
          {
            reference_id: "6abe8c2b30245e854817",
            transaction_type: "Credit",
            status: "Completed",
            amount: 19.14,
            description: "Payment received from Chassidy Hudson",
            date: "2025-03-19 23:50"
          },
          {
              reference_id: "4c0c8759a418e1387b7a",
              transaction_type: "Credit",
              status: "Completed",
              amount: 34.87,
              description: "Refund from Bradtke, Kuhlman and Lynch",
              date: "2025-03-19 23:39"
          },
          {
              reference_id: "28b9528ef7ffec1009b9",
              transaction_type: "Credit",
              status: "Completed",
              amount: 46.78,
              description: "Refund from Kiehn-Kunze",
              date: "2025-03-19 23:20"
          }
        ]
      end

      before do
        allow_any_instance_of(TransactionsScrapperService).to receive(:fetch).and_return(transactions_data)
      end

      it "returns a successful response with transactions data" do
        sign_in user
        post :refresh, params: { account_number: account.account_number }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)).to eq(transactions_data.as_json)
      end
    end

    context "when the requested account doesn't exists" do
      login_user

      it "returns an account not found error response" do
        post :refresh

        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)).to eq({ "error" => "Account not found" })
      end
    end

    context "when parsing transactions fails" do
      let(:user) { create(:user) }
      let!(:account) { create(:account, user: user) }

      before do
        allow_any_instance_of(TransactionsScrapperService).to receive(:fetch).and_raise(StandardError, "some standard error")
      end

      it "returns a standard error response" do
        sign_in user
        post :refresh, params: { account_number: account.account_number }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to eq({ "error" => "some standard error" })
      end
    end

    context "when fetching transactions from API fails" do
      let(:user) { create(:user) }
      let!(:account) { create(:account, user: user) }

      before do
        allow_any_instance_of(BankLoginService).to receive(:login).and_raise(HTTParty::Error, "some API error")
      end

      it "returns a HTTParty error response" do
        sign_in user
        post :refresh, params: { account_number: account.account_number }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to eq({ "error" => "some API error" })
      end
    end
  end

  describe "GET #index" do
    context "when the requested account has transactions" do
      let(:user) { create(:user) }
      let(:account) { create(:account, user: user) }
      let!(:transactions) { create_list(:transaction, 3, account: account) }

      it "returns a list of transactions" do
        sign_in user
        get :index, params: { account_number: account.account_number }

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.size).to eq(3)
        expect(json_response.first).to have_key("reference_id")
        expect(json_response.first).to have_key("transaction_type")
        expect(json_response.first).to have_key("status")
        expect(json_response.first).to have_key("amount")
        expect(json_response.first).to have_key("date")
      end
    end

    context "when transactions exist within the given date range" do
      let(:user) { create(:user) }
      let(:account) { create(:account, user: user) }
      let(:start_date) { Date.today - 5.days }
      let(:end_date) { Date.today }

      let!(:transactions) do
        create_list(:transaction, 3, account: account, date: rand(start_date..end_date))
      end

      it "returns only transactions within the specified date range" do
        sign_in user
        get :index, params: { account_number: account.account_number, start_date: start_date.to_s, end_date: end_date.to_s }

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.size).to eq(3)

        json_response.each do |transaction|
          transaction_date = Date.parse(transaction["date"])
          expect(transaction_date).to be >= start_date
          expect(transaction_date).to be <= end_date
        end
      end
    end

    context "when the requested account has no transactions" do
      let(:user) { create(:user) }
      let(:account) { create(:account, user: user) }

      it "returns a transactions not found error message" do
        sign_in user
        get :index, params: { account_number: account.account_number }

        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)).to eq({ "error" => "Transactions not found" })
      end
    end

    context "when the requested account doesn't exists" do
      login_user
      it "returns a transactions not found error message" do
        get :index, params: { account_number: "549c26ab141d3ff07769" }

        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)).to eq({ "error" => "Account not found" })
      end
    end
  end
end
