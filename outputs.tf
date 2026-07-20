###############################################################################
# tf_mod_azuredevops_feed — outputs
#
# Primary output is `id`; the resource-specific `feed_id` is also emitted for
# cross-module wiring (e.g. tf_mod_azuredevops_serviceendpoint_artifacts,
# pipeline package consumption). No sensitive outputs — this resource family
# emits only IDs/descriptors, never secrets.
###############################################################################

output "id" {
 description = "The ID of the feed (azuredevops_feed)."
 value = azuredevops_feed.this.id
}

output "feed_id" {
 description = "The feed ID — consumed by artifact service connections and pipelines that publish/consume packages."
 value = azuredevops_feed.this.id
}

output "name" {
 description = "The feed name."
 value = azuredevops_feed.this.name
}

output "project_id" {
 description = "The project ID the feed belongs to, or null when the feed is organization-scoped."
 value = azuredevops_feed.this.project_id
}

output "permission_ids" {
 description = "Map of feed-permission resource IDs, keyed by the caller-supplied permission handle."
 value = { for k, p in azuredevops_feed_permission.this: k => p.id }
}

output "permission_identity_ids" {
 description = "Map of resolved identity IDs for each feed permission, keyed by the caller-supplied permission handle."
 value = { for k, p in azuredevops_feed_permission.this: k => p.identity_id }
}

output "retention_policy_id" {
 description = "The ID of the feed retention policy, or null when no retention policy is managed."
 value = try(azuredevops_feed_retention_policy.this["policy"].id, null)
}
