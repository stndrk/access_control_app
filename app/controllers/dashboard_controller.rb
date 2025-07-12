# frozen_string_literal: true

class DashboardController < ApplicationController
  before_action :require_login
  before_action :verify_membership!
  before_action :check_access!

  def index
    @user = current_user
    @membership = @user.memberships.includes(:organization, :role).last
    @organization = @membership&.organization
    @role = @membership&.role

    return unless @organization

    @users_count = @organization.users.count
    @minors_count = @organization.users.where("date_of_birth > ?", 13.years.ago).count
    @participation_rule = ParticipationRule.find_by(organization_id: @organization.id)
    @consents_required = Consent.where(user_id: @organization.users.select(:id)).count
    @verified_consents = Consent.where(user_id: @organization.users.select(:id), verified: true).count
  end
end
