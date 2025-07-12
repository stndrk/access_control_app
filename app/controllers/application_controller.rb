# frozen_string_literal: true

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  helper_method :current_user
  helper_method :current_organization, :current_role, :permission?

  def current_user
    @current_user ||= User.includes(memberships: %i[organization role]).find(session[:user_id]) if session[:user_id]
  end

  def require_login
    redirect_to login_users_path unless current_user
  end

  def current_organization
    current_user.memberships&.first&.organization
  end

  def current_role
    current_user.memberships&.first&.role
  end

  def permission?(permission_name)
    current_role&.permissions&.exists?(resource: permission_name)
  end

  def verify_membership!
    return if current_user.memberships.any?

    redirect_to root_path, alert: t("alerts.organization.access_denied")
  end

  def check_access!
    return if current_user.permission?(:view_organization)

    redirect_to root_path, alert: t("alerts.organization.access_denied")
  end
end
