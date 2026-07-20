# 🔌 Power Platform **Tenant Settings** Terraform Module

> **Manages the single, tenant-wide `powerplatform_tenant_settings` resource** — feature-area toggles that apply to every environment in the tenant (security, data protection, licensing, governance). Every boolean leaf defaults to the most restrictive/"off" posture; the caller must type extra characters to loosen any of them. Built for **microsoft/power-platform ~> 4.1**.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12-7B42BC)
![provider](https://img.shields.io/badge/power--platform-~%3E4.1-742774)
![module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![type](https://img.shields.io/badge/type-standalone-8957E5)
![resources](https://img.shields.io/badge/resources-1-2E7D32)

---

## 🧩 Overview

- 🏗️ Manages one `powerplatform_tenant_settings` resource — a **singleton, tenant-wide** object with
 no `environment_id` input at all. There is exactly one of these per Entra tenant.
- 🔒 Every `disable_*` boolean leaf defaults to `true` (feature OFF) and every `enable_*` boolean leaf
 defaults to `false` (feature OFF) — the empty module call produces the locked-down tenant
 configuration.
- 🌳 Surfaces a **deeply nested** schema — 9 flat top-level toggles plus a `power_platform` object
 with 13 feature-area sub-groups (search, power_apps, power_automate, governance, licensing, and
 more), all assigned as Attributes objects, never classic HCL blocks.
- 🧭 Owns the tenant-wide mechanism (`power_platform.governance.enable_default_environment_routing`
 and its two `environment_routing_target_*` attributes) that auto-assigns newly created personal
 developer environments to an environment group — a setting that lives HERE, not on
 `terraform-power-platform-environment-group` itself.
- ⚠️ **Tenant-wide blast radius.** A change here affects every environment in the tenant
 simultaneously — treat any `apply` of this module as high-risk regardless of the caller's own RBAC
 scope.

> 💡 **Why it matters:** tenant settings are the outermost governance layer in Power Platform — they
> constrain what every environment, regardless of type, is even capable of. Getting the defaults
> right here (restrictive-by-default across ~40 individual toggles) means every environment created
> underneath inherits a conservative security posture without any single environment module needing
> to re-implement it.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
graph TD
 TENANT["Entra / Power Platform Tenant"]:::neutral
 TS["terraform-power-platform-tenant-settings (this module)"]:::this
 TIP["terraform-power-platform-tenant-isolation-policy"]:::neutral
 TC["terraform-power-platform-tenant-capacity"]:::neutral
 EG["terraform-power-platform-environment-group"]:::neutral
 ENV["terraform-power-platform-environment (every environment in tenant)"]:::neutral

 TENANT -->|"scopes"| TS
 TENANT -->|"scopes"| TIP
 TENANT -->|"scopes"| TC
 TS -->|"applies feature-area settings to"| ENV
 TS -->|"governance.environment_routing_target_environment_group_id (documentation-only reference)"| EG

 classDef this fill:#742774,color:#fff,stroke:#742774;
 classDef neutral fill:#E8E8E8,color:#222,stroke:#999;
```

---

## 🧬 What this builds

```mermaid
graph TD
 D1["var.walk_me_opt_out / disable_* flat toggles"]:::input
 D2["var.power_platform (13 nested sub-groups, restrictive-by-default)"]:::input
 D3["var.timeouts"]:::input

 R["powerplatform_tenant_settings.this"]:::this

 O1["output: id"]:::output
 O2["output: power_platform"]:::output
 O3["output: governance"]:::output

 D1 -->|"flat boolean attributes"| R
 D2 -->|"power_platform (nested Attributes object)"| R
 D3 -->|"timeouts"| R

 R -->|"id"| O1
 R -->|"power_platform"| O2
 R -->|"power_platform.governance"| O3

 classDef input fill:#E8E8E8,color:#222,stroke:#999;
 classDef this fill:#742774,color:#fff,stroke:#742774;
 classDef output fill:#E8E8E8,color:#222,stroke:#999;
```

**Resource inventory:** one resource, `powerplatform_tenant_settings.this`. No `for_each` children —
every feature area is a nested Attributes object on the same resource.

---

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `microsoft/power-platform` | `~> 4.1` |
| Provider block | None — the caller's root module configures authentication |

**Schema notes that bite:**
- `power_platform` and its 13 sub-groups are all Plugin-Framework **"(Attributes)"** objects —
 assigned as `power_platform = {... }` object literals, never `power_platform {... }` blocks and
 never `dynamic` blocks.
- `power_platform.licensing.apply_auto_claim_to_only_managed_environments` appears in the provider's
 own **example usage** for this resource but is **absent from the same page's Schema Reference
 section** at provider 4.1.0 — this module intentionally omits it rather than guessing.
- `disable_nps_comments_reachout`, `disable_survey_feedback` (top-level), `power_apps.disable_create_from_image`,
 `power_apps.disable_create_from_figma`, and `intelligence.enable_open_ai_bot_publishing` are all
 flagged **Deprecated** upstream — still functional in 4.1.0, candidates for removal later.
- `power_platform.governance.enable_default_environment_routing` /
 `environment_routing_target_environment_group_id` / `environment_routing_target_security_group_id`
 is the tenant-wide mechanism that complements `terraform-power-platform-environment-group` — routing is
 configured **here**, never as an attribute of the group resource itself.
- Import uses the **tenant GUID**, not an environment id.

---

## 🔑 Required Entra App Registration Permissions & Power Platform Admin Role

- Power Platform Administrator role on the authenticating principal (tenant-wide settings require
 the tenant-level admin role).
- Confirm current Power Platform API app-registration permission scope names against the provider's
 Authentication guide at authoring/deployment time.

## Power Platform Prerequisites

- Power Platform Administrator role.
- This is a tenant-wide, blast-radius resource — treat any `apply` as high-risk regardless of RBAC
 scope.
- No licensing or region prerequisite beyond the admin role above; this resource is not preview.

---

## 📁 Module Structure

```
terraform-power-platform-tenant-settings/
├── providers.tf # required_providers + required_version — no provider {} block
├── variables.tf # 9 flat toggles, power_platform (13 nested sub-groups), timeouts
├── main.tf # single resource "powerplatform_tenant_settings" "this"
├── outputs.tf # id, power_platform, governance
├── README.md # this file
├── SCOPE.md # lightweight standalone scope
└── examples/ # runnable example configurations
```

---

## ⚙️ Quick Start

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"
}
```

> ℹ️ The empty call is intentional — every toggle already defaults to the restrictive/"off" posture.
> The caller's root module configures the `powerplatform` provider block; this module never
> references authentication.

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| *(none)* | — | Tenant-scoped, not environment-scoped — no sibling-module inputs consumed |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Tenant GUID | Reporting/audit tooling |
| `power_platform` | Effective (post-apply) nested feature-area settings | Reporting/audit tooling |
| `governance` | Convenience slice including environment-routing settings | Documentation cross-reference for `terraform-power-platform-environment-group` |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal call — fully restrictive defaults</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"
}
```

> 💡 Every `disable_*` flag defaults to `true` and every `enable_*` flag defaults to `false` — this
> is the complete locked-down posture with zero arguments.
</details>

<details><summary><strong>2 · Re-enabling newsletter and NPS reach-out for a non-regulated tenant</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  disable_newsletter_sendout    = false
  disable_nps_comments_reachout = false
}
```

> ℹ️ `disable_nps_comments_reachout` is flagged Deprecated upstream — still functional in 4.1.0.
</details>

<details><summary><strong>3 · Allowing non-admin environment creation (explicit loosening)</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  disable_environment_creation_by_non_admin_users       = false
  disable_trial_environment_creation_by_non_admin_users = false
}
```

> ⚠️ This bypasses the environment-lifecycle governance the rest of this module library is built
> around — reserve for a sandbox tenant, never for a production financial-services tenant.
</details>

<details><summary><strong>4 · Enabling default environment routing to a group</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    governance = {
      enable_default_environment_routing              = true
      environment_routing_target_environment_group_id = module.environment_group.id
      environment_routing_all_makers                  = false
    }
  }
}
```

> 🔒 `environment_routing_all_makers = false` restricts routing to "New Makers" rather than every
> maker in the tenant — the more conservative of the two documented modes.
</details>

<details><summary><strong>5 · Restricting routing to a specific security group</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    governance = {
      enable_default_environment_routing              = true
      environment_routing_target_environment_group_id = module.environment_group.id
      environment_routing_target_security_group_id    = "9c1d4e2b-6a5f-4b3c-8d7e-2f1a9c6b4d20"
    }
  }
}
```
</details>

<details><summary><strong>6 · Loosening search restrictions for a research/innovation tenant</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    search = {
      disable_docs_search       = false
      disable_community_search  = false
      disable_bing_video_search = true # still restricted — no legitimate business need
    }
  }
}
```
</details>

<details><summary><strong>7 · Allowing guest makers in Power Apps</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    power_apps = {
      enable_guests_to_make = true
    }
  }
}
```

> ⚠️ Verify this aligns with the tenant's guest-access governance before enabling — guests gaining
> maker capability is a real access-expansion event.
</details>

<details><summary><strong>8 · Raising the storage capacity warning threshold</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    licensing = {
      storage_capacity_consumption_warning_threshold = 80
    }
  }
}
```

> ℹ️ Left unset (`null`) by default to use the provider's own default — no restrictive-posture
> interpretation applies to a numeric threshold.
</details>

<details><summary><strong>9 · Enabling tenant capacity/licensing reports for environment admins</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    licensing = {
      enable_tenant_capacity_report_for_environment_admins  = true
      enable_tenant_licensing_report_for_environment_admins = true
    }
  }
}
```
</details>

<details><summary><strong>10 · Enabling Copilot data model sharing for model experimentation</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    model_experimentation = {
      enable_model_data_sharing = true
    }
  }
}
```

> ⚠️ Confirm this is compatible with PII/data-handling policy before enabling — model data sharing
> is a real data-flow decision, not a cosmetic toggle.
</details>

<details><summary><strong>11 · Custom per-operation timeouts</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  timeouts = {
    create = "15m"
    update = "15m"
  }
}
```
</details>

<details><summary><strong>12 · Enabling desktop flow data policy management</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    governance = {
      policy = {
        enable_desktop_flow_data_policy_management = true
      }
    }
  }
}
```
</details>

<details><summary><strong>13 · Allowing deletion of disabled users tenant-wide</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    user_management_settings = {
      enable_delete_disabled_user_in_all_environments = true
    }
  }
}
```

> ℹ️ Complements `terraform-power-platform-user`'s `disable_delete` posture at the individual-user
> level — this toggle governs the tenant-wide cleanup capability instead.
</details>

<details><summary><strong>14 · Fully locked-down regulated-tenant posture (explicit, verbose)</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  walk_me_opt_out                                       = true
  disable_support_tickets_visible_by_all_users          = true
  disable_trial_environment_creation_by_non_admin_users = true
  disable_capacity_allocation_by_environment_admins     = true
  disable_environment_creation_by_non_admin_users       = true
  disable_portals_creation_by_non_admin_users           = true
  disable_newsletter_sendout                            = true

  power_platform = {
    search = {
      disable_docs_search       = true
      disable_community_search  = true
      disable_bing_video_search = true
    }
    power_apps = {
      disable_share_with_everyone              = true
      disable_connection_sharing_with_everyone = true
    }
    intelligence = {
      disable_copilot = true
    }
  }
}
```

> 🔒 Every value shown here already matches this module's default — spelled out explicitly for a
> tenant that wants the posture visible in the diff rather than implicit.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — tenant settings → environment group → routed environment</strong></summary>

```hcl
module "tenant_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-tenant-settings.git?ref=v1.0.0"

  power_platform = {
    governance = {
      enable_default_environment_routing              = true
      environment_routing_target_environment_group_id = module.environment_group.id
      environment_routing_all_makers                  = false
    }
  }
}

module "environment_group" {
  source = "git::https://github.com/microsoftexpert/terraform-power-platform-environment-group.git?ref=v1.0.0"

  display_name = "Personal Developer Environments"
}
```

> ⚠️ `tenant_settings` and `environment_group` have no direct Terraform attribute dependency between
> each other in this direction (routing target is set FROM tenant_settings, referencing the group's
> `id`) — `depends_on` is unnecessary since `module.environment_group.id` is already an implicit
> reference.
</details>

---

## 📥 Inputs

| Group | Variables |
|---|---|
| Flat top-level toggles | `walk_me_opt_out`, `disable_support_tickets_visible_by_all_users`, `disable_trial_environment_creation_by_non_admin_users`, `disable_capacity_allocation_by_environment_admins`, `disable_environment_creation_by_non_admin_users`, `disable_portals_creation_by_non_admin_users`, `disable_newsletter_sendout`, `disable_nps_comments_reachout` (deprecated), `disable_survey_feedback` (deprecated) — all default `true` |
| Nested feature areas | `power_platform` (object; 13 sub-groups — `search`, `teams_integration`, `power_apps`, `power_automate`, `environments`, `governance`, `licensing`, `power_pages`, `champions`, `intelligence`, `model_experimentation`, `catalog_settings`, `user_management_settings`) |
| Universal tail | `timeouts` |

<details><summary>Full <code>variables.tf</code> schema</summary>

```hcl
variable "walk_me_opt_out" {
  type    = bool
  default = true
}

variable "disable_support_tickets_visible_by_all_users" {
  type    = bool
  default = true
}

variable "disable_trial_environment_creation_by_non_admin_users" {
  type    = bool
  default = true
}

variable "disable_capacity_allocation_by_environment_admins" {
  type    = bool
  default = true
}

variable "disable_environment_creation_by_non_admin_users" {
  type    = bool
  default = true
}

variable "disable_portals_creation_by_non_admin_users" {
  type    = bool
  default = true
}

variable "disable_newsletter_sendout" {
  type    = bool
  default = true
}

variable "disable_nps_comments_reachout" {
  type    = bool
  default = true # deprecated upstream
}

variable "disable_survey_feedback" {
  type    = bool
  default = true # deprecated upstream
}

variable "power_platform" {
  type = object({
    search = optional(object({
      disable_docs_search       = optional(bool, true)
      disable_community_search  = optional(bool, true)
      disable_bing_video_search = optional(bool, true)
    }), {})
    teams_integration = optional(object({
      share_with_colleagues_user_limit = optional(number)
    }), {})
    power_apps = optional(object({
      disable_share_with_everyone              = optional(bool, true)
      enable_guests_to_make                    = optional(bool, false)
      disable_maker_match                      = optional(bool, true)
      disable_unused_license_assignment        = optional(bool, true)
      disable_create_from_image                = optional(bool, true) # deprecated
      disable_create_from_figma                = optional(bool, true) # deprecated
      disable_connection_sharing_with_everyone = optional(bool, true)
    }), {})
    power_automate = optional(object({
      disable_copilot = optional(bool, true)
    }), {})
    environments = optional(object({
      disable_preferred_data_location_for_teams_environment = optional(bool, true)
    }), {})
    governance = optional(object({
      disable_admin_digest                                      = optional(bool, true)
      disable_developer_environment_creation_by_non_admin_users = optional(bool, true)
      enable_default_environment_routing                        = optional(bool, false)
      environment_routing_all_makers                            = optional(bool, false)
      environment_routing_target_environment_group_id           = optional(string)
      environment_routing_target_security_group_id              = optional(string)
      policy = optional(object({
        enable_desktop_flow_data_policy_management = optional(bool, false)
      }), {})
    }), {})
    licensing = optional(object({
      disable_billing_policy_creation_by_non_admin_users    = optional(bool, true)
      enable_tenant_capacity_report_for_environment_admins  = optional(bool, false)
      enable_tenant_licensing_report_for_environment_admins = optional(bool, false)
      disable_use_of_unassigned_ai_builder_credits          = optional(bool, true)
      storage_capacity_consumption_warning_threshold        = optional(number)
    }), {})
    power_pages = optional(object({}), {})
    champions = optional(object({
      disable_champions_invitation_reachout    = optional(bool, true)
      disable_skills_match_invitation_reachout = optional(bool, true)
    }), {})
    intelligence = optional(object({
      disable_copilot               = optional(bool, true)
      enable_open_ai_bot_publishing = optional(bool, false) # deprecated
    }), {})
    model_experimentation = optional(object({
      enable_model_data_sharing = optional(bool, false)
      disable_data_logging      = optional(bool, true)
    }), {})
    catalog_settings = optional(object({
      power_catalog_audience_setting = optional(string)
    }), {})
    user_management_settings = optional(object({
      enable_delete_disabled_user_in_all_environments = optional(bool, false)
    }), {})
  })
  default = {}
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = {}
}
```
</details>

---

## 🧾 Outputs

| Output | Description | Sensitive/Conditional |
|---|---|---|
| `id` | Tenant GUID | — |
| `power_platform` | Effective (post-apply) nested feature-area settings | — |
| `governance` | Convenience slice of `power_platform.governance` | — |

---

## 🧠 Architecture Notes

- **Every nested feature area is an Attributes object, not a classic HCL block.** `main.tf` assigns
 `power_platform = var.power_platform` directly as a single object literal — there is no
 `dynamic "power_platform"` block anywhere, since the Plugin-Framework schema has no repeating
 collection here to iterate over.
- **Recursive optional-object defaulting is what makes the empty call work.** Every sub-group of
 `power_platform` is `optional(object({...}), {})`, and every leaf inside each sub-group carries its
 own `optional(bool, <restrictive-default>)`. Terraform's recursive defaulting (1.3+) fills in every
 unset leaf's own default when the caller omits the sub-group entirely — this is why
 `module "x" { source = "..." }` alone produces the fully locked-down tenant configuration.
- **`governance.enable_default_environment_routing` is the real mechanism behind
 `terraform-power-platform-environment-group`'s auto-assignment story.** There is no equivalent
 attribute on `powerplatform_environment_group` itself — routing is configured entirely from this
 module.
- **This is a true singleton.** There is one `powerplatform_tenant_settings` object per tenant; a
 second `module` block targeting the same tenant with different values will fight the first one for
 ownership of the same underlying tenant-wide state.

---

## 🧱 Design Principles

| Default | Opt-out |
|---|---|
| Every `disable_*` toggle defaults to `true` (feature OFF) | Caller sets it to `false` explicitly |
| Every `enable_*` toggle defaults to `false` (feature OFF) | Caller sets it to `true` explicitly |
| No `tags` variable (this provider has no tagging concept) | N/A |
| No `provider {}` block, no credential-shaped variable | Caller's root module configures auth |

---

## 🚀 Runbook

```powershell
cd terraform-power-platform-tenant-settings
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin consumption at `?ref=v1.0.0`, never a branch. This is a plan-only authoring process — a human
runs `terraform apply` from CI after review. Given the tenant-wide blast radius, review this
module's plan output with particular care before any apply.

---

## 🧪 Testing

`terraform validate` and `fmt -check` confirm the configuration is internally consistent and
correctly typed — they do **not** confirm the Power Platform API will accept a given nested toggle
combination for your specific tenant/license SKU. Only a live `terraform plan` against a real tenant
exercises those constraints; this module's authoring process is plan-only and does not perform that
exercise.

---

## 💬 Example Output

```
$ terraform output
id = "3fa85f64-5717-4562-b3fc-2c963f66afa6"
power_platform = {
 "governance" = {
 "enable_default_environment_routing" = false
 "environment_routing_all_makers" = false
 "environment_routing_target_environment_group_id" = null
 "environment_routing_target_security_group_id" = null
...
 }
...
}
governance = {
 "enable_default_environment_routing" = false
 "environment_routing_all_makers" = false
 "environment_routing_target_environment_group_id" = null
 "environment_routing_target_security_group_id" = null
 "disable_admin_digest" = true
 "disable_developer_environment_creation_by_non_admin_users" = true
 "policy" = {
 "enable_desktop_flow_data_policy_management" = false
 }
}
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `plan` shows a diff on a nested toggle you never set | Recursive optional-object defaulting filled in this module's restrictive default, differing from the provider's own out-of-the-box value | Expected — this module's defaults intentionally diverge from the provider's permissive defaults; set the value explicitly if you want a different posture |
| Setting `power_platform.licensing.apply_auto_claim_to_only_managed_environments` fails at `plan` time with "unsupported argument" | This attribute appears in the provider's example usage but not in the 4.1.0 Schema Reference | Confirmed omission — re-check the live provider schema for a future provider version before adding it |
| A second `module` block targeting the same tenant produces conflicting plans | `powerplatform_tenant_settings` is a true singleton — only one Terraform-managed instance should exist per tenant | Consolidate to a single module instance per tenant |
| `enable_default_environment_routing = true` doesn't seem to route new environments | `environment_routing_target_environment_group_id` was left unset | Both must be set together — routing has no effect without a target group |

---

## 🔗 Related Docs

- [microsoft/power-platform provider docs](https://registry.terraform.io/providers/microsoft/power-platform/latest/docs)
- `terraform-power-platform-environment-group` (environment-routing target), `terraform-power-platform-tenant-isolation-policy`,
 `terraform-power-platform-tenant-capacity` (tenant-scope siblings)
- This module's `SCOPE.md`

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
