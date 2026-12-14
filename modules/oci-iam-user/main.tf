locals {
  name = "${var.project}-${var.environment}-${var.name}"
}

resource "oci_identity_user" "main" {
  compartment_id = var.tenancy_ocid
  name           = local.name
  description    = coalesce(var.description, "${local.name} user")
  email          = var.email
  freeform_tags  = var.tags
}

resource "oci_identity_group" "main" {
  compartment_id = var.tenancy_ocid
  name           = local.name
  description    = "${local.name} group"
  freeform_tags  = var.tags
}

resource "oci_identity_user_group_membership" "main" {
  user_id  = oci_identity_user.main.id
  group_id = oci_identity_group.main.id
}

resource "oci_identity_policy" "main" {
  count          = length(var.policy_statements) > 0 ? 1 : 0
  compartment_id = coalesce(var.policy_compartment_id, var.tenancy_ocid)
  name           = local.name
  description    = "${local.name} policy"
  statements     = [for s in var.policy_statements : replace(s, "{group}", oci_identity_group.main.name)]
  freeform_tags  = var.tags
}
