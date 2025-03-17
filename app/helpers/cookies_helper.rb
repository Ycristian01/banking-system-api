module CookiesHelper
  def get_cookies(response)
    cookies = response.headers["set-cookie"]

    raise ERRORS["cookies_failed"] unless cookies

    cookies
  end
end
