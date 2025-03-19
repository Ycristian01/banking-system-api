FactoryBot.define do
  factory :account do
    association :user 
    account_number { "36e56efc74f2e93cdebd" }
    account_type { "USD Account" }
    currency { "USD" }
    current_balance { 1000.50 }
    available_balance { 800.75 }
    url_index { 1 }
  end
end