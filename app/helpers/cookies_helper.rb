module CookiesHelper
  def get_cookies(response)
    cookies = response.headers["set-cookie"]

    raise StandardError, "bank cookies not found in response" unless cookies

    cookies
  end
end
