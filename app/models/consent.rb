# frozen_string_literal: true

class Consent < ApplicationRecord
  belongs_to :user

  validates :parent_email, presence: true
end
