# frozen_string_literal: true

class Organization < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_one :participation_rule, dependent: :destroy
end
