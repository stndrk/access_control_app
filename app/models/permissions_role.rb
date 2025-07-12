# frozen_string_literal: true

class PermissionsRole < ApplicationRecord
  belongs_to :role
  belongs_to :permission
end
