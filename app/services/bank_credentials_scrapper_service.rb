class BankCredentialsScrapperService
  attr_reader :endpoint

  ERRORS = {
    "request_failed" => "Bank request failed with status: ",
    "token_failed" => "authenticity_token not found in response",
    "cookies_failed" => "bank cookies not found in response",
  }

  def initialize(endpoint)
    @endpoint = endpoint
  end

  def fetch_bank_credentials
    response = HTTParty.get("#{Constants::BANK_URL}#{endpoint}")

    raise "#{ERRORS["request_failed"]}#{response.code}" unless response.success?

    doc = Nokogiri::HTML(response.body)

    bank_token = doc.at('input[name="authenticity_token"]')&.[]("value")

    raise ERRORS["token_failed"] unless bank_token

    bank_cookies = get_cookies(response)

    raise ERRORS["cookies_failed"] unless bank_cookies

    [bank_token, bank_cookies]
  end

  private

  def get_cookies(response)
    response.headers["set-cookie"]
  end
end
