# SCOPE — `terraform-azuredevops-feed`

> **Module type:** `composite`  ·  **Provider:** `microsoft/azuredevops` (`>= 1.0, < 2.0`)  ·  **Scope:** organization-scoped (project scope optional)

Azure Artifacts feed with its role assignments and retention policy behind one composite boundary. The feed may be **organization- or project-scoped** (`project_id` optional). NOTE: the permission resource is singular `azuredevops_feed_permission`.

---

## In-scope resources

Primary resource (`this`): **`azuredevops_feed`**. Tightly-coupled children are managed via `for_each` over `map(object(...))` — no `count`.

- `azuredevops_feed`  ← primary `this`
- `azuredevops_feed_permission`  ← `for_each = var.permissions` (map, 0..N role grants)
- `azuredevops_feed_retention_policy`  ← `for_each = var.retention_policy != null ? { policy = … } : {}` (0..1 per feed)

## Out-of-scope resources (consumed by ID)

- None — this module is self-contained for its resource family. Org-scoped by default; project scope and identity descriptors are optional caller inputs.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `project_id` *(optional)* | `string` | `terraform-azuredevops-project` — **omit for an organization-scoped feed** |
| `permissions[*].identity_descriptor` | `string` | `terraform-azuredevops-group` (`descriptor`), built-in / Entra group descriptors |

> Organization URL and auth (PAT or service principal) are supplied by the provider configuration in the root, not by this module.

## Required Azure DevOps scopes / auth

| Scope / Role | PAT scope | Service-principal role | Required for |
|---|---|---|---|
| Packaging | `Packaging (Read, Write & Manage)` | Feed Owner *(auto for Project Collection Administrator / Azure Artifacts Administrator)* | Creating/updating/deleting `azuredevops_feed` |
| Feed administration | `Packaging (Read, Write & Manage)` | Feed Owner on the feed | Managing `azuredevops_feed_permission` — only Feed Owners may add/remove role assignments |
| Retention policy | `Packaging (Read, Write & Manage)` | Feed Owner on the feed | Managing `azuredevops_feed_retention_policy` — Feed Owner required to set retention |
| Project scope (optional) | `Project and Team (Read)` | member of the target project | Resolving `project_id` for a project-scoped feed |

> ⚠️ Creating an **organization-scoped** feed — or any feed where the identity is not already a **Feed Owner** — requires **Project Collection Administrator** rights, or an explicit Azure Artifacts *"Who can create / administer feeds"* delegation. Confirm the running identity holds the collection-level role **before** `apply`; a missing grant surfaces as `403 Forbidden`, not a validation error.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Primary resource ID (`azuredevops_feed`) | downstream module references |
| `feed_id` | Resource-specific feed ID for cross-module wiring | `terraform-azuredevops-serviceendpoint-artifacts`, publish/restore pipeline tasks |
| `name` | Feed name | logging / audit |
| `project_id` | Project ID, or `null` when org-scoped | scope-aware wiring / audit |
| `permission_ids` | Map of permission resource IDs by handle | audit |
| `permission_identity_ids` | Map of resolved identity IDs by handle | audit |
| `retention_policy_id` | Retention policy ID, or `null` when none (`try`-guarded) | audit |

> No sensitive outputs — the module emits IDs, names, and identity descriptors only, never secrets.

## Provider gotchas

- **Scope is effectively permanent.** Feeds may be organization- or project-scoped (`project_id` optional), but organization-scoped feeds **cannot be converted** to project-scoped, and the provider treats a `project_id` change as destroy/recreate.
- **Name reservation.** A feed name can be **reserved for up to 15 minutes** after a permanent delete; renames/recreates may transiently fail with a name conflict during that window.
- **`azuredevops_feed_permission` is singular** (verified name). The role enum is `reader` / `contributor` / `collaborator` / `administrator`, mapping to the UI roles Feed Reader / Feed Publisher / Feed and Upstream Reader / Feed Owner respectively.
- **Retention is single-instance per feed** and modeled as a `{ policy = … }` toggle map (no `count`). A version is deleted only when **both** `count_limit` is reached **and** it hasn't been downloaded within `days_to_keep_recently_downloaded_packages`; packages promoted to a view are exempt. `feed_id` and `project_id` on the policy are immutable.
- **Children inherit `project_id`** from the keystone (`each.value.project_id != null ? … : var.project_id`); each may override per entry.
- **Eventual consistency.** Feed/permission writes propagate asynchronously; a new permission may take a moment to apply for a pipeline build identity.
- **No secrets** in this resource family → no `sensitive` variables/outputs and no `nonsensitive()` unwrapping required.

## Design decisions

- Keystone `azuredevops_feed.this`; permissions and retention policy are children.
- Org-or-project scope kept flexible via optional `project_id`, inherited by children.
- Retention modeled as `optional(object)` rendered through a toggle map to honor the "no `count`" composite rule while remaining 0-or-1.
- Permissions keyed by a caller-supplied stable handle so role grants are stable across plans.

---

> Regenerate the RAG index after editing this file: `ingest_internal_standards_azuredevops.py`.
