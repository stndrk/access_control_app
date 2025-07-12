# frozen_string_literal: true

class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.references :organization
      t.string :name
      t.string :email
      t.datetime :date_of_birth
      t.string :mobile
      t.string :refresh_token
      t.string :password_digest
      t.boolean :active, default: true, null: false

      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end
