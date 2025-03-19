require "nokogiri"

class AccountsScrapperService
  attr_accessor :current_user

  ERRORS = {
    "not_in_dashboard" => "The accounts dashboard request was not successful"
  }

  def initialize(current_user)
    @current_user = current_user
  end


  def fetch
    response = BankLoginService.new(@current_user).login
    accounts = extract_accounts(response.body)

    store_accounts(accounts)

    accounts
  end

  private

  def store_accounts(accounts)
    accounts.each_with_index do |account, index|
      existing_account = Account.find_by(account_number: account[:account_number], user: @current_user)

      if existing_account
        existing_account.update!(
          account_type: account[:account_type],
          current_balance: account[:current_balance],
          available_balance: account[:available_balance]
        )
        next
      end

      Account.create!(
        user: @current_user,
        account_type: account[:account_type],
        account_number: account[:account_number],
        current_balance: account[:current_balance],
        available_balance: account[:available_balance],
        currency: account[:currency],
        url_index: index + 1 # IMPROVEMENT: get url_index from <a class="text-decoration-none" href="/dashboard/bank_account/1">
      )
    end
  end

  def extract_accounts(html)
    doc = Nokogiri::HTML(html)

    raise StandardError, ERRORS["not_in_dashboard"] unless doc.at("title")&.text == "Dashboard - My Accounts" # IMPROVEMENT: use global settings to set html classes

    accounts = doc.css(".card.h-100.hover-shadow") # IMPROVEMENT: use global settings to set html classes

    return [] if accounts.empty?

    account_data = accounts.map do |account| # IMPROVEMENT: use global settings to set html classes
      {
        account_number: account.at_css(".font-monospace")&.text&.strip,
        account_type: account.at_css(".card-title")&.text&.strip,
        currency: account.at_css("h3")&.text&.strip[0..2],
        current_balance: account.at_css("h3")&.text&.strip&.gsub(/[^\d.-]/, "").to_d,
        available_balance: account.at_css("h4.text-success")&.text&.strip&.gsub(/[^\d.-]/, "").to_d
      }
    end

    account_data
  end
end
