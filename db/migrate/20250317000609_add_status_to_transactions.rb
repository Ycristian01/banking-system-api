class AddStatusToTransactions < ActiveRecord::Migration[8.0]
  def change
    add_column :transactions, :status, :string, null: false
  end
end
