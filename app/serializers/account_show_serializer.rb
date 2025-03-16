class AccountShowSerializer
  include JSONAPI::Serializer
  attributes :account_type, :account_number, :current_balance, :available_balance
end
