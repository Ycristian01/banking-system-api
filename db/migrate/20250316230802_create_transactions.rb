class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.datetime :date, null: false
      t.string :description
      t.string :reference_id, null: false
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.decimal :running_balance, precision: 15, scale: 2, null: false
      t.string :transaction_type, null: false
      t.references :account, null: false, foreign_key: true

      t.timestamps
    end
  end
end
