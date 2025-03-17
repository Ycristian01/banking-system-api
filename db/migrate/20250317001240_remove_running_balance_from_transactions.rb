class RemoveRunningBalanceFromTransactions < ActiveRecord::Migration[8.0]
  def change
    remove_column :transactions, :running_balance, :decimal
  end
end
