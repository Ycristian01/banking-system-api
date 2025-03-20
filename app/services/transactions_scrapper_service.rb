require "nokogiri"
include CookiesHelper

class TransactionsScrapperService
  attr_reader :account, :cookies, :page

  ERRORS = {
    "transactions_failed" => "The transactions fetching request was not successful",
    "attributes_left" => "The transaction attributes are incomplete:",
    "service_unavailable" => "The API service is temporarily unavailable"
  }

  def initialize(account, cookies, page = 1)
    @account = account
    @cookies = cookies
    @page = page
  end

  def fetch
    transactions = build_transactions

    store_transactions(transactions)

    transactions
  end

  private

  def build_transactions
    transactions = []

    response = fetch_transactions

    transactions = parse_transactions(response.body)
  end

  def fetch_transactions
    response = HTTParty.get("#{Constants::BANK_URL + Constants::DASHBOARD_EP}#{@account.url_index}/transactions_table#{@page > 1 ? "?page=#{@page}" : ''}",
      headers: { "Cookie" => @cookies }
    )

    raise HTTParty::Error, ERRORS["transactions_failed"] unless response.success?

    check_if_service_unavailable(response.body)

    response
  end

  def check_if_service_unavailable(html)
    doc = Nokogiri::HTML(html)

    error_container_exists = doc.css(".error-container")
    error_message_exists = doc.at_css("h2")&.text&.strip == "Service Temporarily Unavailable"

    raise HTTParty::Error, ERRORS["service_unavailable"] if error_container_exists && error_message_exists
  end

  def parse_transactions(html)
    doc = Nokogiri::HTML(html)
    transactions = []

    doc.css("tbody tr").each do |row|
      columns = row.css("td")
      next if columns.empty?

      transactions << {
        reference_id: columns[0]&.text&.strip,
        transaction_type: columns[3]&.text&.strip,
        status: columns[5]&.text&.strip,
        amount: extract_amount(columns[4]&.text),
        description: columns[2]&.text&.strip,
        date: columns[1]&.text&.strip
      }

      raise StandardError, "#{ERRORS["attributes_left"]} #{transactions.last}" if transactions.last.values.any?(&:blank?)
    end

    transactions
  end

  def extract_amount(text)
    match = text.strip.match(/([+-])\s*([A-Z]+)([\d,.]+)/)
    return { value: nil, currency: nil } unless match

    value = match[3].gsub(",", "").to_f
    value *= -1 if match[1] == "-"

    value
  end

  def store_transactions(transactions)
    transactions.each_with_index do |transaction, index|
      existing_transaction = Transaction.find_by(reference_id: transaction[:reference_id], account: @account)

      next if existing_transaction

      Transaction.create!(
        account: @account,
        reference_id: transaction[:reference_id],
        transaction_type: transaction[:transaction_type],
        status: transaction[:status],
        amount: transaction[:amount],
        description: transaction[:description],
        date: transaction[:date]
      )
    end
  end
end
