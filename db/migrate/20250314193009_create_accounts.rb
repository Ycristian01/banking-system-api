class CreateAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :accounts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :account_type, null: false
      t.string :account_number, null: false
      t.decimal :current_balance, precision: 15, scale: 2, default: 0.0
      t.decimal :available_balance, precision: 15, scale: 2, default: 0.0

      t.timestamps
    end
    add_index :accounts, :account_number, unique: true
  end
end
