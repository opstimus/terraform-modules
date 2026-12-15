output "user_id" {
  description = "The OCID of the user."
  value       = oci_identity_user.main.id
}

output "user_name" {
  description = "The name of the user."
  value       = oci_identity_user.main.name
}

output "group_id" {
  description = "The OCID of the user's group."
  value       = oci_identity_group.main.id
}

output "group_name" {
  description = "The name of the user's group."
  value       = oci_identity_group.main.name
}

output "policy_id" {
  description = "The OCID of the policy, if one was created."
  value       = length(var.policy_statements) > 0 ? oci_identity_policy.main[0].id : null
}
