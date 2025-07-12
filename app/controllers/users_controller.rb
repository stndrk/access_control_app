# frozen_string_literal: true

class UsersController < ApplicationController
  def show
    rule = ParticipationRule.find_by(organization_id: params[:organization_id])

    if rule
      render json: rule.slice(:min_age, :max_age, :content_filter)
    else
      render json: {error: "Rule not found"}, status: :not_found
    end
  end

  def new
    @user = User.new
    @organizations = Organization.all
    @roles = Role.all
  end

  def create # rubocop:disable Metrics/AbcSize
    @organizations = Organization.all
    @roles = Role.all

    if User.exists?(email: params[:user][:email])
      redirect_to login_users_path, notice: t("users.already_exists_alert")
      return
    end

    create_params = user_params.merge!(organization_id: params[:organization_id])
    @user = User.new(create_params)

    if @user.save
      Membership.create!(user: @user, organization_id: params[:organization_id], role_id: params[:role_id])
      Consent.create!(user: @user, parent_email: params[:parent_email], verified: params[:parent_email].present?) if params[:parent_email].present?
      redirect_to login_users_path, notice: t("users.created_successfully")
    else
      flash.now[:alert] = @user.errors.full_messages.join(", ")
      render :new, status: :unprocessable_entity
    end
  end

  def login
    if request.post?
      email = params[:email]
      password = params[:password]
      @user = User.find_by(email: email)

      if @user&.authenticate(password)
        @user.memberships.includes(:organization, :role).last
        session[:user_id] = @user.id
        redirect_to dashboard_path, notice: "Welcome, #{@user.name}"
      else
        flash.now[:alert] = t("users.invalid_credentials")
        render :login, status: :unauthorized
      end
    else
      render :login
    end
  end

  private

  def user_params
    params.expect(user: %i[name email password mobile date_of_birth])
  end
end
