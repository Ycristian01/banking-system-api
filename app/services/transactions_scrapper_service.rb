require "nokogiri"
include CookiesHelper

class TransactionsScrapperService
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

    transactions
  end

  def fetch_transactions
    response = HTTParty.get("#{Constants::BANK_URL}#{Constants::DASHBOARD_EP}#{@account.url_index}/transactions_table#{@page > 1 ? "?page=#{@page}" : ''}",
      headers: { "Cookie" => @cookies }
    )
  end

  def parse_transactions(html)
    doc = Nokogiri::HTML(html)
    transactions = []

    doc.css("tbody tr").each do |row|
      columns = row.css("td")
      next if columns.empty?

      reference_id = columns[0].text.strip
      date = columns[1].text.strip
      description = columns[2].text.strip
      transaction_type = columns[3].text.strip
      amount = extract_amount(columns[4].text)
      status = columns[5].text.strip

      transactions << {
        reference_id: reference_id,
        transaction_type: transaction_type,
        status: status,
        amount: amount[:value],
        description: description,
        date: date
      }
    end

    transactions
  end

  def extract_amount(text)
    match = text.strip.match(/([+-])\s*([A-Z]+)([\d,.]+)/)
    return { value: nil, currency: nil } unless match

    value = match[3].gsub(",", "").to_f
    value *= -1 if match[1] == "-"

    { value: value, currency: match[2] }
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
