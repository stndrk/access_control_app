# frozen_string_literal: true

class CreateConsents < ActiveRecord::Migration[8.0]
  def change
    create_table :consents do |t|
      t.references :user, null: false, foreign_key: true
      t.string :parent_email
      t.boolean :verified, default: true, null: false

      t.timestamps
    end
  end
end
