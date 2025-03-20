FactoryBot.define do
  factory :account do
    association :user
    account_number { SecureRandom.hex(10) }
    account_type { "#{Constants::CURRENCYS[Random.new.rand(0..4)]} Account" }
    currency { Constants::CURRENCYS[Random.new.rand(0..4)] }
    current_balance { 1000.50 }
    available_balance { 800.75 }
    url_index { 1 }
  end
end
