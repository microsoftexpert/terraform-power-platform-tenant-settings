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

# Minimal call — every toggle already defaults to the restrictive/"off" posture.
module "tenant_settings" {
 source = "../.."
}

output "tenant_settings_id" {
 value = module.tenant_settings.id
}
