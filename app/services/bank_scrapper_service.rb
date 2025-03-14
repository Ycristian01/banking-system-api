require "nokogiri"

class BankScrapperService
  attr_accessor :current_user

  ERRORS = {
    "login_failed" => "Bank login request failed with status: ",
    "not_in_dashboard" => "There was an error with the accounts data fetching",
  }

  def initialize(current_user)
    @current_user = current_user
  end

  def fetch_bank_data
    login_response = bank_login
    accounts = accounts_fetching(login_response)
    
    complete_accounts = build_transactions(accounts, login_response.headers["set-cookie"])

    complete_accounts
  end

  private

  def build_transactions(accounts, cookies)
    transactions = []
    page = 1
    complete_accounts = accounts

    accounts.each_with_index do |account, index|
      loop do
        puts "Fetching transactions for account ##{index + 1}, page #{page}..."
        response = fetch_transactions(cookies, index + 1, page)
        page_transactions = parse_transactions(page, response.body)

        break if page_transactions.empty?

        transactions.concat(page_transactions)
        page += 1
      end
      page = 1
      complete_accounts[index][:transactions] = transactions
      transactions = []
    end

    complete_accounts
  end

  def fetch_transactions(cookies, index, page)
    response = HTTParty.get("#{Constants::BANK_URL}#{Constants::DASHBOARD_EP}#{index}/transactions_table#{page > 1 ? "?page=#{page}" : ''}",
      headers: { "Cookie" => cookies }
    )
  end

  def parse_transactions(page, html)
    doc = Nokogiri::HTML(html)
    transactions = []

    doc.css('tbody tr').each do |row|
      columns = row.css('td')
      next if columns.empty?

      reference_number = columns[0].text.strip
      date = columns[1].text.strip
      description = columns[2].text.strip
      transaction_type = columns[3].text.strip
      amount = extract_amount(columns[4].text)
      status = columns[5].text.strip

      transactions << {
        page: page,
        date: date,
        description: description,
        reference_number: reference_number,
        amount: amount[:value],
        currency: amount[:currency],
        transaction_type: transaction_type,
        status: status
      }
    end

    transactions
  end

  def extract_amount(text)
    match = text.strip.match(/([+-])\s*([A-Z]+)([\d,.]+)/)
    return { value: nil, currency: nil } unless match

    value = match[3].gsub(',', '').to_f
    value *= -1 if match[1] == '-'

    { value: value, currency: match[2] }
  end

  def bank_login
    token, cookies = BankCredentialsScrapperService.new(Constants::LOGIN_EP).fetch_bank_credentials
    
    response = HTTParty.post("#{Constants::BANK_URL}#{Constants::LOGIN_EP}",
      headers: {
        "Cookie" => cookies,
        "Content-Type" => "application/x-www-form-urlencoded"
      },
      body: {
        authenticity_token: token,
        user: { email: Constants::BANK_USERNAME, password: Constants::BANK_PASSWORD }
      }
    )

    raise "#{ERRORS["login_failed"]}#{response.code}" unless response.success?

    response
  end

  def accounts_fetching(response)
    doc = Nokogiri::HTML(response.body)

    raise ERRORS["not_in_dashboard"] unless doc.at('title')&.text == 'Dashboard - My Accounts'

    accounts = doc.css(".card.h-100.hover-shadow")

    account_data = accounts.map do |account|
      {
        account_type: account.at_css(".card-title")&.text&.strip,
        account_number: account.at_css(".font-monospace")&.text&.strip,
        current_balance: account.at_css("h3")&.text&.strip,
        available_balance: account.at_css("h4.text-success")&.text&.strip
      }
    end

    account_data
  end
end