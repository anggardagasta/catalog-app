class CreateCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :categories, id: :uuid do |t|
      t.string :name, limit: 100, null: false
      t.boolean :publish, default: false

      t.timestamps null: false
    end
  end
end
