class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.bigint :price, null: false, default: 0
      t.references :currency, null: false, foreign_key: true

      t.timestamps
    end
  end
end
