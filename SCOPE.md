# SCOPE.md — terraform-power-platform-tenant-settings

## Design intent
Manages the single, tenant-wide `powerplatform_tenant_settings` resource — configuration options
that apply to every environment in the tenant (security, data protection, licensing, feature-area
toggles). This is a singleton-like resource: it takes no `environment_id` input at all, and there is
exactly one tenant settings object per Entra tenant. Every boolean leaf defaults to the most
restrictive/"off" posture per this suite's secure-by-default convention — the caller must type extra
characters to loosen any individual toggle.

## In scope
- `powerplatform_tenant_settings.this` (single resource, no children — every nested feature area is
  an embedded Attributes object on the same resource, not a separate child resource)

## Consumes
| Input | Type | Source module |
|---|---|---|
| *(none)* | — | This module consumes no sibling-module outputs — it is tenant-scoped, not environment-scoped. |

## Required Entra App Registration Permissions & Power Platform Admin Role
- Power Platform Administrator role on the authenticating principal (tenant-wide settings require
  the tenant-level admin role, not an environment-scoped role).
- Confirm current Power Platform API app-registration permission scope names against the provider's
  Authentication guide at authoring/deployment time — Microsoft has renamed and restructured these
  scopes across provider versions.

## Power Platform Prerequisites
- Power Platform Administrator role.
- This is a tenant-wide, blast-radius resource — changes here affect every environment in the
  tenant, not a single environment. Treat any `apply` of this module as a high-risk, high-review
  change regardless of the caller's own RBAC scope.
- No licensing or region prerequisite beyond the admin role above; this resource is not preview.

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `id` | Tenant GUID — this resource's own read-only identifier | Reporting/audit tooling |
| `power_platform` | Effective (post-apply) nested feature-area settings | Reporting/audit tooling |
| `governance` | Convenience slice of `power_platform.governance`, including the environment-routing settings | Documentation cross-reference for `terraform-power-platform-environment-group` (routing is configured HERE, not on the group resource) |

## Provider gotchas
- **Deeply nested Attributes, not classic HCL blocks.** `power_platform` and its 13 sub-groups
  (`search`, `teams_integration`, `power_apps`, `power_automate`, `environments`, `governance`,
  `licensing`, `power_pages`, `champions`, `intelligence`, `model_experimentation`,
  `catalog_settings`, `user_management_settings`) are all Plugin-Framework "(Attributes)" objects —
  assigned as `power_platform = { ... }` object literals, never `power_platform { ... }` blocks.
- **`power_platform.licensing.apply_auto_claim_to_only_managed_environments` appears in the
  provider's own EXAMPLE USAGE but not in its Schema Reference section** for this provider version.
  This module intentionally omits it rather than guessing — re-confirm against
  the live provider schema before adding it in a future revision.
- **`disable_nps_comments_reachout` and `disable_survey_feedback` (top-level) and
  `power_apps.disable_create_from_image` / `disable_create_from_figma` and
  `intelligence.enable_open_ai_bot_publishing` (nested) are all flagged Deprecated upstream** — still
  present and functional in 4.1.0, but candidates for removal in a future provider major version.
- **`governance.enable_default_environment_routing` /
  `environment_routing_target_environment_group_id` / `environment_routing_target_security_group_id`
  are the mechanism that complements `terraform-power-platform-environment-group`.** Auto-assignment of
  newly created personal developer environments to a group is configured HERE, tenant-wide — the
  `powerplatform_environment_group` resource itself has no equivalent routing attribute.
- **Import uses the tenant GUID**, not an environment id:
  `terraform import powerplatform_tenant_settings.example 00000000-0000-0000-0000-000000000000`.

## Design decisions
- Every `disable_*` boolean leaf defaults to `true` and every `enable_*` boolean leaf defaults to
  `false`, uniformly, rather than a bespoke per-field security judgment call. This is a deliberate,
  documented, mechanical application of this suite's "most restrictive posture" rule so the empty
  module call is always the locked-down tenant configuration and every loosened toggle is an
  explicit, auditable diff in the caller's `.tf` file.
- Numeric/string leaves with no restrictive-posture interpretation
  (`teams_integration.share_with_colleagues_user_limit`,
  `licensing.storage_capacity_consumption_warning_threshold`,
  `catalog_settings.power_catalog_audience_setting`) are left unset (`null`) rather than assigned an
  arbitrary "conservative" number/string not documented by the provider.
- No `validation {}` enum was added for `catalog_settings.power_catalog_audience_setting` — the
  provider's docs do not enumerate a definitive legal value set for this attribute at authoring
  time; a closed enum here would risk going stale.
