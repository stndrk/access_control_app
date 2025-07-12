# frozen_string_literal: true

class User < ApplicationRecord
  # include Authentication

  belongs_to :organization
  has_many :memberships, dependent: :destroy
  has_many :roles, through: :memberships
  has_one :consent, dependent: :destroy

  has_secure_password
  validates :name, :email, :mobile, presence: true
  validates :password, presence: true, on: :create

  def self.find_from_access_token(access_token)
    token = MessageEncryptor.decrypt(access_token)
    find_by(id: Rails.cache.read(token))
  end

  scope :minors, -> { where("DATE_PART('year', AGE(date_of_birth)) < 18") }
  scope :adults, -> { where("DATE_PART('year', AGE(date_of_birth)) >= 18") }

  def minor?
    date_of_birth && age < 18
  end

  def age
    ((Time.zone.now - date_of_birth.to_time) / 1.year.seconds).floor
  end

  def role?(role_name)
    roles.exists?(name: role_name)
  end

  def permission?(permission_name)
    permissions = roles.flat_map(&:permissions).map(&:resource)
    permissions.include?(permission_name.to_s)
  end

  def age_group
    return unless age

    case age
    when 0..12 then "child"
    when 13..17 then "teen"
    else "adult"
    end
  end

  private

  def validate_age
    return if date_of_birth.blank?

    user_age = ((Time.zone.today - date_of_birth).to_i / 365.25).floor
    return unless user_age < 13 && consent != true

    errors.add(:base, "Parental consent is required for users under 13")
  end
end
