require "rails_helper"

RSpec.describe AccountsScrapperService do
  let(:user) { create(:user) }
  let(:service) { described_class.new(user) }
  let(:bank_login_service) { instance_double("BankLoginService") }

  before do
    allow(BankLoginService).to receive(:new).with(user).and_return(bank_login_service)
  end

  describe "#fetch accounts data from API" do
    context "when the response contains valid account data" do
      let(:html_response) { file_fixture("/accounts/accounts-dashboard.html").read }

      before do
        allow(bank_login_service).to receive(:login).and_return(double(body: html_response))
      end

      it "parses accounts correctly" do
        accounts = service.fetch
        expect(accounts).not_to be_empty
        expect(accounts).to all(include(
          account_number: a_kind_of(String),
          account_type: a_kind_of(String),
          currency: a_kind_of(String),
          current_balance: a_kind_of(BigDecimal),
          available_balance: a_kind_of(BigDecimal),
          url_index: a_kind_of(Integer)
        ))
      end

      it "stores accounts correctly" do
        expect { service.fetch }.to change { Account.count }.by(5)
        account = Account.last
        expect(account.account_number).to eq("8bff0e6ee99d9a289fa3")
        expect(account.account_type).to eq("COP Account")
        expect(account.currency).to eq("COP")
        expect(account.current_balance).to eq(150000000.00.to_d)
        expect(account.available_balance).to eq(150000000.00.to_d)
        expect(account.url_index).to eq(5)
      end
    end

    context "when the account already exists" do
      let(:html_response) { file_fixture("/accounts/single-account-dashboard.html").read }
      let!(:existing_account) { create(:account, user: user, account_number: "36e56efc74f2e93cdebd") }

      before do
        allow(bank_login_service).to receive(:login).and_return(double(body: html_response))
      end

      it "updates existing accounts" do
        expect { service.fetch }.not_to change { Account.count }
        expect(existing_account.reload.current_balance).not_to be_nil
        expect(existing_account.current_balance).to eq(19000)
        expect(existing_account.available_balance).to eq(7000)
        expect(existing_account.account_type).to eq("FAK Account")
        expect(existing_account.url_index).to eq(3)
      end
    end

    context "when the response is not the dashboard" do
      let(:invalid_html_response) { "<html><head><title>Invalid Page</title></head></html>" }

      before do
        allow(bank_login_service).to receive(:login).and_return(double(body: invalid_html_response))
      end

      it "raises an error" do
        expect { service.fetch }.to raise_error(StandardError, "The accounts dashboard request was not successful")
      end
    end

    context "when the response contains no accounts" do
      let(:empty_html_response) { file_fixture("/accounts/empty-accounts-dashboard.html").read }

      before do
        allow(bank_login_service).to receive(:login).and_return(double(body: empty_html_response))
      end

      it "does not create any accounts" do
        expect { service.fetch }.not_to change { Account.count }
        accounts = service.fetch
        expect(accounts).to be_empty
      end
    end
  end
end
