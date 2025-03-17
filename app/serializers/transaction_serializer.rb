class TransactionSerializer
  include JSONAPI::Serializer
  attributes :reference_id, :transaction_type, :amount, :status, :description, :date
end
