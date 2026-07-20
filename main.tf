# Tenant-wide, singleton-like resource — no environment_id, no for_each children. Every nested
# settings group is assigned as a plain Attributes object (var.power_platform passed straight
# through), never a classic HCL block or dynamic block, per this provider's Plugin-Framework schema.
#
# SECURE BY DEFAULT: every boolean leaf in variables.tf already defaults to the restrictive/"off"
# posture, so the empty module call (`module "tenant_settings" { source =... }`) produces the
# locked-down tenant configuration without the caller needing to know every individual toggle.
resource "powerplatform_tenant_settings" "this" {
 walk_me_opt_out = var.walk_me_opt_out
 disable_support_tickets_visible_by_all_users = var.disable_support_tickets_visible_by_all_users
 disable_trial_environment_creation_by_non_admin_users = var.disable_trial_environment_creation_by_non_admin_users
 disable_capacity_allocation_by_environment_admins = var.disable_capacity_allocation_by_environment_admins
 disable_environment_creation_by_non_admin_users = var.disable_environment_creation_by_non_admin_users
 disable_portals_creation_by_non_admin_users = var.disable_portals_creation_by_non_admin_users
 disable_newsletter_sendout = var.disable_newsletter_sendout
 disable_nps_comments_reachout = var.disable_nps_comments_reachout
 disable_survey_feedback = var.disable_survey_feedback

 power_platform = var.power_platform

 timeouts = var.timeouts
}
