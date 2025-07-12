# frozen_string_literal: true

Rails.logger.info "Running seeds in #{Rails.env}"

# --- Organizations ---
orgs = [
  "Happy Fintech Pvt Ltd",
  "GrowWell Capital",
  "NextGen Credit",
  "Smart Loans Inc",
  "Bright Future Finance"
].map {|name| Organization.find_or_create_by!(name: name, active: true) }

# --- Roles ---
role_definitions = {
  "Super Admin" => "super_admin",
  "Admin"       => "admin",
  "Manager"     => "manager",
  "Reviewer"    => "reviewer",
  "User"        => "user"
}

roles = {}
role_definitions.each do |name, code|
  roles[name] = Role.find_or_create_by!(code: code) {|r| r.name = name }
end

# --- Permissions ---
permissions = [
  {name: "view_organization", description: "Can view organization details"},
  {name: "manage_memberships", description: "Can manage members within the organization"},
  {name: "assign_roles", description: "Can assign or change user roles"},
  {name: "view_reports", description: "Can view organization analytics and reports"}
].map do |perm|
  Permission.find_or_create_by!(resource: perm[:name]) {|p| p.description = perm[:description] }
end

# --- ParticipationRule per Organization ---
ParticipationRule.create!(
  organization_id: 1,
  min_age:         13,
  max_age:         18,
  content_filter:  "teen"
)

ParticipationRule.create!(
  organization_id: 2,
  min_age:         18,
  max_age:         99,
  content_filter:  "adult"
)

ParticipationRule.create!(
  organization_id: 3,
  min_age:         21,
  max_age:         50,
  content_filter:  "adult"
)
# --- RolePermissions per Organization ---
orgs.each do |_org|
  roles.each_value do |role|
    permissions.each do |perm|
      PermissionsRole.find_or_create_by!(
        role:       role,
        permission: perm
      )
    end
  end
end

Rails.logger.debug "Seeded Organizations, Roles, Permissions, and RolePermissions"
