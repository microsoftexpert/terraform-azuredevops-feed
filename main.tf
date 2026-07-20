###############################################################################
# tf_mod_azuredevops_feed — main
#
# Keystone resource `this` (azuredevops_feed) plus tightly-coupled children
# rendered with for_each over map(object(...)). No `count` anywhere.
#
# The feed is org- or project-scoped via var.project_id. Children inherit that
# project scope by default and may override it per entry.
###############################################################################

# ---------------------------------------------------------------------------
# Keystone — the feed (organization- or project-scoped)
# ---------------------------------------------------------------------------
resource "azuredevops_feed" "this" {
 name = var.name
 project_id = var.project_id

 dynamic "features" {
 for_each = var.features != null ? [var.features]: []
 content {
 permanent_delete = try(features.value.permanent_delete, false)
 restore = try(features.value.restore, false)
 }
 }

 dynamic "timeouts" {
 for_each = length([for v in var.timeouts: v if v != null]) > 0 ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 read = try(timeouts.value.read, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}

# ---------------------------------------------------------------------------
# Child — feed permissions (role assignments), keyed by caller handle
# ---------------------------------------------------------------------------
resource "azuredevops_feed_permission" "this" {
 for_each = var.permissions

 feed_id = azuredevops_feed.this.id
 identity_descriptor = each.value.identity_descriptor
 role = each.value.role
 project_id = each.value.project_id != null ? each.value.project_id: var.project_id
 display_name = try(each.value.display_name, null)

 dynamic "timeouts" {
 for_each = try(each.value.timeouts, null) != null ? [each.value.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 read = try(timeouts.value.read, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}

# ---------------------------------------------------------------------------
# Child — feed retention policy (at most one per feed)
# ---------------------------------------------------------------------------
resource "azuredevops_feed_retention_policy" "this" {
 for_each = var.retention_policy != null ? { policy = var.retention_policy }: {}

 feed_id = azuredevops_feed.this.id
 project_id = each.value.project_id != null ? each.value.project_id: var.project_id
 count_limit = each.value.count_limit
 days_to_keep_recently_downloaded_packages = each.value.days_to_keep_recently_downloaded_packages

 dynamic "timeouts" {
 for_each = try(each.value.timeouts, null) != null ? [each.value.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 read = try(timeouts.value.read, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
