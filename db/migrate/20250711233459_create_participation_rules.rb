# frozen_string_literal: true

class CreateParticipationRules < ActiveRecord::Migration[8.0]
  def change
    create_table :participation_rules do |t|
      t.references :organization, null: false, foreign_key: true
      t.integer :min_age
      t.integer :max_age
      t.string :content_filter

      t.timestamps
    end
  end
end
