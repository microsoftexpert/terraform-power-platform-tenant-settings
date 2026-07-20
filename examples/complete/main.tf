terraform {
 required_version = ">= 1.12.0"

 required_providers {
 powerplatform = {
 source = "microsoft/power-platform"
 version = "~> 4.1"
 }
 }
}

provider "powerplatform" {
 use_cli = true
}

# Explicit, verbose regulated-tenant posture, plus tenant-wide default environment routing to a
# personal-developer-environment group.
module "tenant_settings" {
 source = "../.."

 disable_environment_creation_by_non_admin_users = true
 disable_trial_environment_creation_by_non_admin_users = true
 disable_portals_creation_by_non_admin_users = true

 power_platform = {
 search = {
 disable_docs_search = true
 disable_community_search = true
 disable_bing_video_search = true
 }
 power_apps = {
 disable_share_with_everyone = true
 disable_connection_sharing_with_everyone = true
 }
 intelligence = {
 disable_copilot = true
 }
 governance = {
 enable_default_environment_routing = true
 environment_routing_target_environment_group_id = var.developer_environment_group_id
 environment_routing_all_makers = false
 }
 }

 timeouts = {
 create = "15m"
 update = "15m"
 }
}

variable "developer_environment_group_id" {
 type = string
 description = "GUID of the environment group new personal developer environments should be routed into (see terraform-power-platform-environment-group)."
}

output "tenant_settings_id" {
 value = module.tenant_settings.id
}

output "governance" {
 value = module.tenant_settings.governance
}
