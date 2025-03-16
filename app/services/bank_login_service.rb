class BankLoginService
  attr_accessor :current_user

  ERRORS = {
    "login_failed" => "The bank login request was not successful",
    "request_failed" => "Bank request failed with status: ",
    "token_failed" => "authenticity_token not found in response",
    "cookies_failed" => "bank cookies not found in response"
  }

  def initialize(current_user)
    @current_user = current_user
  end

  def login
    token, login_cookies = fetch_bank_credentials(Constants::LOGIN_EP)

    response = HTTParty.post("#{Constants::BANK_URL}#{Constants::LOGIN_EP}",
      headers: {
        "Cookie" => login_cookies,
        "Content-Type" => "application/x-www-form-urlencoded"
      },
      body: {
        authenticity_token: token,
        user: { email: Constants::BANK_USERNAME, password: Constants::BANK_PASSWORD }
      }
    )

    raise "#{ERRORS["login_failed"]}" unless response.success?

    store_cookies(get_cookies(response))

    response
  end

  private

  def fetch_bank_credentials(endpoint)
    response = HTTParty.get("#{Constants::BANK_URL}#{endpoint}")

    raise "#{ERRORS["request_failed"]}#{response.code}" unless response.success?

    doc = Nokogiri::HTML(response.body)

    bank_token = doc.at('input[name="authenticity_token"]')&.[]("value")

    raise ERRORS["token_failed"] unless bank_token

    cookies = get_cookies(response)

    [ bank_token, cookies ]
  end

  def get_cookies(response)
    cookies = response.headers["set-cookie"]

    raise ERRORS["cookies_failed"] unless cookies

    cookies
  end

  def store_cookies(cookies)
    @current_user.update(bank_cookies: cookies)
  end
end
