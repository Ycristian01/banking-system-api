FactoryBot.define do
  factory :transaction do
    association :account
    reference_id { SecureRandom.hex(10) }
    transaction_type { "Debit" }
    status { "Complete" }
    amount { 1000.50 }
    description { "Generic transaction" }
    date { Date.current }
  end
end
