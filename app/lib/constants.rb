module Constants
  BANK_URL = ENV["BANK_TESTING_URL"]
  BANK_USERNAME = ENV["BANK_TESTING_USERNAME"]
  BANK_PASSWORD = ENV["BANK_TESTING_PASSWORD"]
  LOGIN_EP = "/users/sign_in"
  DASHBOARD_EP = "/dashboard/bank_account/"
  CURRENCYS = [ "USD", "EUR", "VES", "DOP", "COP" ]
end
