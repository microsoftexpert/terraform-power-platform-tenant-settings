output "id" {
 description = "Tenant GUID — this resource's own read-only identifier (imported/addressed by tenant id, not an environment-scoped GUID)."
 value = powerplatform_tenant_settings.this.id
}

output "power_platform" {
 description = "Effective (post-apply) nested Power Platform feature-area settings — the full object emitted back by the provider after defaults are applied."
 value = powerplatform_tenant_settings.this.power_platform
}

output "governance" {
 description = <<-EOT
 Convenience slice of power_platform.governance — includes enable_default_environment_routing,
 environment_routing_target_environment_group_id, and environment_routing_target_security_group_id,
 the tenant-wide mechanism that complements terraform-power-platform-environment-group by
 auto-assigning newly created personal developer environments to a group.
 EOT
 value = powerplatform_tenant_settings.this.power_platform.governance
}
