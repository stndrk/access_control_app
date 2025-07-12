# frozen_string_literal: true

class CreatePermissions < ActiveRecord::Migration[8.0]
  def change
    create_table :permissions do |t|
      t.string :resource
      t.string :description
      t.string :action

      t.timestamps
    end
  end
end
