###############################################################################
# tf_mod_azuredevops_feed — variables
#
# Composite module. Keystone: azuredevops_feed (`this`).
# Children (for_each over map(object(...)) — no count):
# - azuredevops_feed_permission (role assignments on the feed)
# - azuredevops_feed_retention_policy (0-or-1 per feed)
#
# SCOPE: the feed is ORGANIZATION- or PROJECT-scoped. `project_id` is OPTIONAL —
# when null the feed (and its children, unless individually overridden) is
# created at the organization level.
###############################################################################

variable "name" {
 description = <<EOT
The name of the Feed.

NOTE: effectively IMMUTABLE — changing it forces a destroy/recreate. Because of
an ADO limitation the feed name can be RESERVED for up to 15 minutes after a
permanent delete, so renames/recreates may briefly fail with a name-conflict.
EOT
 type = string

 validation {
 condition = length(var.name) > 0
 error_message = "name must be a non-empty string."
 }
}

variable "project_id" {
 description = <<EOT
Optional project scope for the feed. When set, the feed is created inside the
project; when null (the default) the feed is created at the ORGANIZATION level.

IMMUTABLE — changing this forces a destroy/recreate. Wire from
tf_mod_azuredevops_project (project_id output) for a project-scoped feed.

This value is also used as the default `project_id` for every child permission
and for the retention policy, unless those entries override it explicitly.
EOT
 type = string
 default = null
}

variable "features" {
 description = <<EOT
Optional `features` block controlling feed delete/restore behavior. Omit (null)
to accept provider defaults (both false).
{
 permanent_delete = optional(bool, false) # permanently remove the feed on destroy
 restore = optional(bool, false) # restore a soft-deleted feed on create (if possible)
}
EOT
 type = object({
 permanent_delete = optional(bool, false)
 restore = optional(bool, false)
 })
 default = null
}

variable "permissions" {
 description = <<EOT
Map of feed role assignments, keyed by a caller-supplied stable string (e.g. the
group/identity handle). Each entry assigns one role to one identity descriptor.
{
 "<handle>" = {
 identity_descriptor = string # descriptor of the identity (e.g. group.descriptor)
 role = string # reader | contributor | collaborator | administrator
 display_name = optional(string) # display name for the assignment
 project_id = optional(string) # overrides the module project_id for this entry
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }))
 }
}

NOTE: identity descriptors are identity references, not secrets. Grant the
least privilege required — `reader` is the safe default for consumers.
EOT
 type = map(object({
 identity_descriptor = string
 role = string
 display_name = optional(string)
 project_id = optional(string)
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }))
 }))
 default = {}

 validation {
 condition = alltrue([
 for p in values(var.permissions):
 contains(["reader", "contributor", "collaborator", "administrator"], p.role)
 ])
 error_message = "Each permission role must be one of: reader, contributor, collaborator, administrator."
 }

 validation {
 condition = alltrue([
 for p in values(var.permissions): length(p.identity_descriptor) > 0
 ])
 error_message = "Each permission must set a non-empty identity_descriptor."
 }
}

variable "retention_policy" {
 description = <<EOT
Optional feed retention policy (at most one per feed). Omit (null) to leave the
feed without a managed retention policy.
{
 count_limit = number # max versions kept per package (> 0)
 days_to_keep_recently_downloaded_packages = number # grace days for recently downloaded packages (>= 0)
 project_id = optional(string) # overrides the module project_id; IMMUTABLE
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }))
}

NOTE: `feed_id` and `project_id` on the retention policy are IMMUTABLE — changing
them forces a new policy.
EOT
 type = object({
 count_limit = number
 days_to_keep_recently_downloaded_packages = number
 project_id = optional(string)
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }))
 })
 default = null

 validation {
 condition = var.retention_policy == null ? true: var.retention_policy.count_limit > 0
 error_message = "retention_policy.count_limit must be greater than 0."
 }

 validation {
 condition = var.retention_policy == null ? true: var.retention_policy.days_to_keep_recently_downloaded_packages >= 0
 error_message = "retention_policy.days_to_keep_recently_downloaded_packages must be >= 0."
 }
}

variable "timeouts" {
 description = <<EOT
Optional Terraform operation timeouts for the feed (azuredevops_feed). Per-child
timeouts are set inside each `permissions` / `retention_policy` entry.
{
 create = optional(string) # defaults to 10m
 read = optional(string) # defaults to 5m
 update = optional(string) # defaults to 10m
 delete = optional(string) # defaults to 10m
}
EOT
 type = object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = {}
}
