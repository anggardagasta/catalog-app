class AddIndexesToTablesForPerformance < ActiveRecord::Migration[8.0]
  def change
    # Index on products.category_id for foreign key lookups (already created by references)
    # Index on categories.name for searching categories by name
    add_index :categories, :name
    # Index on products.name for searching products by name
    add_index :products, :name
  end
end
