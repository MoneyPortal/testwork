class CreateLedgerTransfers < ActiveRecord::Migration[8.1]
  def change
    create_table :ledger_transfers do |t|
      t.references :order, null: true, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.integer :amount, null: false

      t.timestamps
    end
  end
end
