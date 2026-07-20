# powerplatform_tenant_settings is a TENANT-WIDE, SINGLETON-LIKE resource — it takes no
# environment_id input at all (see this suite's Environment & tenant model). Every boolean toggle in
# this file defaults to the most restrictive / "off" posture per this suite's secure-by-default convention:
# every `disable_*` attribute defaults to `true` (feature turned OFF) and every `enable_*` attribute
# defaults to `false` (feature left OFF). The caller must type extra characters to loosen any of
# these — flipping a `disable_*` to `false` or an `enable_*` to `true` is an explicit, tenant-wide
# blast-radius decision.
#
# Schema note: the live schema (confirmed against the live provider schema, provider 4.1.0) exposes
# `power_platform.licensing.apply_auto_claim_to_only_managed_environments` in the resource's own
# EXAMPLE USAGE block, but that attribute does NOT appear in the same page's Schema Reference section
# for `power_platform.licensing`. Per this library's rule that live schema is ground truth, this
# module intentionally OMITS that attribute rather than guessing at it — do not add it speculatively;
# re-confirm against the live provider schema before adding it in a future revision.

variable "walk_me_opt_out" {
 type = bool
 default = true
 description = <<-EOT
 Opts the tenant out of in-product "Walk Me" guided-tour nudges. Defaults to true (opted out) —
 the more conservative posture for a regulated environment; set to false to re-enable guidance
 overlays tenant-wide.
 EOT
}

variable "disable_support_tickets_visible_by_all_users" {
 type = bool
 default = true
 description = <<-EOT
 Restricts visibility of support tickets so they are not visible tenant-wide by all users.
 Defaults to true (restricted/off posture). Tenant-wide blast radius: false makes every open
 support ticket visible to every user in the tenant.
 EOT
}

variable "disable_trial_environment_creation_by_non_admin_users" {
 type = bool
 default = true
 description = <<-EOT
 Prevents non-admin users from self-service-creating Trial environments. Defaults to true
 (restricted). Tenant-wide blast radius: false lets any licensed user spin up Trial environments
 without admin involvement.
 EOT
}

variable "disable_capacity_allocation_by_environment_admins" {
 type = bool
 default = true
 description = <<-EOT
 Prevents Environment Admins (a role scoped below Power Platform Administrator) from allocating
 add-on capacity. Defaults to true (restricted) — capacity allocation stays with tenant admins.
 See https://learn.microsoft.com/power-platform/admin/capacity-add-on.
 EOT
}

variable "disable_environment_creation_by_non_admin_users" {
 type = bool
 default = true
 description = <<-EOT
 Prevents non-admin users from self-service-creating environments of any type. Defaults to true
 (restricted). Tenant-wide blast radius: false lets any licensed user create environments,
 bypassing the environment-lifecycle governance this module library is built around. See
 https://learn.microsoft.com/power-platform/admin/control-environment-creation.
 EOT
}

variable "disable_portals_creation_by_non_admin_users" {
 type = bool
 default = true
 description = <<-EOT
 Prevents non-admin users from self-service-creating Power Pages (portal) sites. Defaults to true
 (restricted) — portals are externally facing by nature, so this is a meaningful blast-radius
 control.
 EOT
}

variable "disable_newsletter_sendout" {
 type = bool
 default = true
 description = "Suppresses Power Platform newsletter sendout tenant-wide. Defaults to true (suppressed)."
}

variable "disable_nps_comments_reachout" {
 type = bool
 default = true
 description = <<-EOT
 DEPRECATED upstream (still present in the 4.1.0 schema, flagged Deprecated by the provider —
 expect removal in a future provider major version). Suppresses NPS comment reach-out
 tenant-wide. Defaults to true (suppressed).
 EOT
}

variable "disable_survey_feedback" {
 type = bool
 default = true
 description = <<-EOT
 DEPRECATED upstream (still present in the 4.1.0 schema, flagged Deprecated by the provider —
 expect removal in a future provider major version). Suppresses in-product survey feedback
 prompts tenant-wide. Defaults to true (suppressed).
 EOT
}

variable "power_platform" {
 type = object({
 search = optional(object({
 disable_docs_search = optional(bool, true)
 disable_community_search = optional(bool, true)
 disable_bing_video_search = optional(bool, true)
 }), {})

 teams_integration = optional(object({
 # Numeric threshold, not a boolean gate — no restrictive/permissive posture to default to.
 # Left unset (null) to use the provider's own default; set explicitly for a tighter cap.
 share_with_colleagues_user_limit = optional(number)
 }), {})

 power_apps = optional(object({
 disable_share_with_everyone = optional(bool, true)
 enable_guests_to_make = optional(bool, false)
 disable_maker_match = optional(bool, true)
 disable_unused_license_assignment = optional(bool, true)
 disable_create_from_image = optional(bool, true) # deprecated upstream
 disable_create_from_figma = optional(bool, true) # deprecated upstream
 disable_connection_sharing_with_everyone = optional(bool, true)
 }), {})

 power_automate = optional(object({
 disable_copilot = optional(bool, true)
 }), {})

 environments = optional(object({
 disable_preferred_data_location_for_teams_environment = optional(bool, true)
 }), {})

 governance = optional(object({
 disable_admin_digest = optional(bool, true)
 disable_developer_environment_creation_by_non_admin_users = optional(bool, true)
 # enable_default_environment_routing / environment_routing_target_* are the mechanism that
 # complements terraform-power-platform-environment-group: setting this true auto-assigns newly
 # created personal developer environments to the target group/security-group below. Defaults
 # to false (off) — routing is an explicit, tenant-wide opt-in.
 enable_default_environment_routing = optional(bool, false)
 environment_routing_all_makers = optional(bool, false)
 environment_routing_target_environment_group_id = optional(string)
 environment_routing_target_security_group_id = optional(string)
 policy = optional(object({
 enable_desktop_flow_data_policy_management = optional(bool, false)
 }), {})
 }), {})

 licensing = optional(object({
 disable_billing_policy_creation_by_non_admin_users = optional(bool, true)
 enable_tenant_capacity_report_for_environment_admins = optional(bool, false)
 enable_tenant_licensing_report_for_environment_admins = optional(bool, false)
 disable_use_of_unassigned_ai_builder_credits = optional(bool, true)
 # Numeric threshold, not a boolean gate — left unset (null) to use the provider's default.
 storage_capacity_consumption_warning_threshold = optional(number)
 }), {})

 # power_platform.power_pages exposes no configurable attributes in the live 4.1.0 schema — an
 # empty Attributes object. Modeled here for schema completeness / forward compatibility only.
 power_pages = optional(object({}), {})

 champions = optional(object({
 disable_champions_invitation_reachout = optional(bool, true)
 disable_skills_match_invitation_reachout = optional(bool, true)
 }), {})

 intelligence = optional(object({
 disable_copilot = optional(bool, true)
 enable_open_ai_bot_publishing = optional(bool, false) # deprecated upstream
 }), {})

 model_experimentation = optional(object({
 enable_model_data_sharing = optional(bool, false)
 disable_data_logging = optional(bool, true)
 }), {})

 catalog_settings = optional(object({
 # No closed legal-value enum documented on this page at authoring time — left as a plain
 # string rather than a validation {} block that could go stale. Confirm current legal values
 # against the live provider schema before relying on a specific value in production.
 power_catalog_audience_setting = optional(string)
 }), {})

 user_management_settings = optional(object({
 enable_delete_disabled_user_in_all_environments = optional(bool, false)
 }), {})
 })

 default = {}

 description = <<-EOT
 Deeply-nested Power Platform feature-area settings, assigned as a single Attributes object (this
 provider's Plugin-Framework schema — never a classic HCL block, never a dynamic block). Every
 leaf boolean defaults to the most restrictive / "off" posture: `disable_*` defaults to true,
 `enable_*` defaults to false. Numeric/string leaves with no restrictive-posture interpretation
 (share_with_colleagues_user_limit, storage_capacity_consumption_warning_threshold,
 power_catalog_audience_setting) are left unset (null) to use the provider's own default.

 Sub-groups: search, teams_integration, power_apps, power_automate, environments, governance
 (incl. nested policy), licensing, power_pages, champions, intelligence, model_experimentation,
 catalog_settings, user_management_settings.

 governance.enable_default_environment_routing / environment_routing_target_environment_group_id /
 environment_routing_target_security_group_id are the tenant-wide mechanism that complements
 terraform-power-platform-environment-group: this is how newly created personal developer
 environments get auto-assigned to a group, not an attribute of the environment-group resource
 itself.
 EOT
}

variable "timeouts" {
 type = object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = {}
 description = <<-EOT
 Per-operation timeout overrides, e.g. { create = "30m" }. Uses provider defaults when unset.
 This provider has no tagging concept — do not add a tags variable.
 EOT
}
