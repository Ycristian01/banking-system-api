require "rails_helper"

RSpec.describe TransactionsScrapperService do
  let(:account) { create(:account) }
  let(:cookies) { "_tesote_interview_session	9TYjYxnYEvlBd8VHeeVP3" }
  let(:page) { 1 }
  let(:service) { described_class.new(account, cookies, page) }

  describe "#fetch" do
    before do
      allow(service).to receive(:fetch_transactions).and_return(double(success?: true, body: response_body))
    end

    context "when transactions are fetched successfully" do
      let(:response_body) { file_fixture("/transactions/transactions.html").read }

      it "parses the transactions correctly" do
        allow_any_instance_of(TransactionsScrapperService).to receive(:extract_amount).and_return(100.50)

        transactions = service.fetch
        expect(transactions).not_to be_empty
        expect(transactions).to all(include(
          reference_id: a_kind_of(String),
          transaction_type: a_kind_of(String),
          status: a_kind_of(String),
          description: a_kind_of(String),
          date: a_kind_of(String),
          amount: a_kind_of(Float),
        ))
      end

      it "stores transactions correctly" do
        expect { service.fetch }.to change { Transaction.count }.by(15)

        transaction = Transaction.last
        expect(transaction.reference_id).to eq("441a64d789a70db02d57")
        expect(transaction.transaction_type).to eq("Debit")
        expect(transaction.status).to eq("Completed")
        expect(transaction.description).to eq("Aerodynamic Concrete Plate purchase")
        expect(transaction.date).to eq("2025-03-18 18:37")
        expect(transaction.amount).to eq(-49.49.to_d)
      end
    end

    context "when transactions already exists in DB" do
      let(:response_body) { file_fixture("/transactions/single-transaction.html").read }
      let!(:existing_transaction) { create(:transaction, account: account, reference_id: "441a64d789a70db02d57") }

      it "skip existing transactions" do
        expect { service.fetch }.not_to change { Transaction.count }
      end
    end
  end

  describe "#fetch_transactions" do
    before do
      allow(HTTParty).to receive(:get).and_return(double(success?: true, body: "<html></html>"))
    end

    context "when the fetch request is successful" do
      it "fetches transactions correctly" do
        response = service.send(:fetch_transactions)
        expect(response).to be_truthy
      end
    end

    context "when request fails" do
      before do
        allow(HTTParty).to receive(:get).and_return(double(success?: false))
      end

      it "raises an error" do
        expect { service.send(:fetch_transactions) }.to raise_error(HTTParty::Error, "The transactions fetching request was not successful")
      end
    end

    context "when the API service is unavailable" do
      let(:response_body) { file_fixture("/transactions/unavailable-transactions.html").read }

      before do
        allow(HTTParty).to receive(:get).and_return(double(success?: true, body: response_body))
      end

      it "raises an error" do
        expect { service.send(:fetch_transactions) }.to raise_error(HTTParty::Error, "The API service is temporarily unavailable")
      end
    end
  end

  describe "#parse_transactions" do
  let(:response_body) { file_fixture("/transactions/incomplete-transactions.html").read }

    it "raises an error if attributes are missing" do
      expect { service.send(:parse_transactions, response_body) }
        .to raise_error(StandardError, /The transaction attributes are incomplete:/)
    end
  end
end
