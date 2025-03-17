class AddUrlIndexToAccounts < ActiveRecord::Migration[8.0]
  def change
    add_column :accounts, :url_index, :integer
  end
end
