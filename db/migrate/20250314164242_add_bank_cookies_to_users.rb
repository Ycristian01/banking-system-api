class AddBankCookiesToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :bank_cookies, :string
  end
end
