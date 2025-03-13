require "nokogiri"

class BankScrapperService
  BANK_URL = ENV["BANK_TESTING_URL"]
  BANK_USERNAME = ENV["BANK_TESTING_USERNAME"]
  BANK_PASSWORD = ENV["BANK_TESTING_PASSWORD"]

  def bank_login
    token, cookies = auth_token_and_cookies

    response_login = HTTParty.post("#{BANK_URL}/users/sign_in",
      headers: {
        "Cookie" => cookies,
        "Content-Type" => "application/x-www-form-urlencoded"
      },
      body: {
        authenticity_token: token,
        user: { email: BANK_USERNAME, password: BANK_PASSWORD }
      }
    )

    accounts_info(response_login)
  end

  private

  def accounts_info(response)
    doc = Nokogiri::HTML(response.body)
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

  def auth_token_and_cookies
    response = HTTParty.get("#{BANK_URL}/users/sign_in")
    doc = Nokogiri::HTML(response.body)

    token = doc.at('input[name="authenticity_token"]')&.[]("value")

    [ token, get_cookies(response) ]
  end

  def get_cookies(response)
    response.headers["set-cookie"]
  end
end
