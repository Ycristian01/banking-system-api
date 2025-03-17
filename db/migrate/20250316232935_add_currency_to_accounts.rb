class AddCurrencyToAccounts < ActiveRecord::Migration[8.0]
  def change
    add_column :accounts, :currency, :string
  end
end
