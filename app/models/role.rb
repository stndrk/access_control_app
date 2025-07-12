# frozen_string_literal: true

class Role < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :permissions_roles, dependent: :destroy
  has_many :permissions, through: :permissions_roles
end
