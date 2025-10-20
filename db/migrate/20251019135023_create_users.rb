class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users, id: :uuid do |t|
      t.string :username, limit: 50, null: false
      t.string :email, limit: 100, null: false
      t.string :password_digest, limit: 255, null: false

      t.timestamps null: false
    end
    add_index :users, :username, unique: true
    add_index :users, :email, unique: true
  end
end
