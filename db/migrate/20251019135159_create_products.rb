class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products, id: :uuid do |t|
      t.string :name, limit: 100, null: false
      t.references :category, null: false, foreign_key: { on_delete: :restrict }, type: :uuid
      t.boolean :publish, default: false

      t.timestamps null: false
    end
  end
end
