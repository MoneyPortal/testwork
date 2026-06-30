class CreateCurrencies < ActiveRecord::Migration[8.1]
  def change
    create_table :currencies do |t|
      t.string :name, null: false
      t.string :symbol, null: false
      t.integer :decimals, null: false, default: 2

      t.timestamps
    end

    add_index :currencies, :name, unique: true
  end
end
