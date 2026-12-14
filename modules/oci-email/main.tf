data "oci_email_configuration" "main" {
  compartment_id = var.compartment_id
}

resource "oci_email_email_domain" "main" {
  compartment_id = var.compartment_id
  name           = var.domain_name
  description    = coalesce(var.description, "${var.project}-${var.environment} email domain")
  freeform_tags  = var.tags
}

resource "oci_email_dkim" "main" {
  email_domain_id = oci_email_email_domain.main.id
  name            = coalesce(var.dkim_selector, "${var.project}-${var.environment}")
  description     = "${var.project}-${var.environment} DKIM for ${var.domain_name}"
  freeform_tags   = var.tags
}

resource "oci_email_email_return_path" "main" {
  count              = var.enable_return_path ? 1 : 0
  parent_resource_id = oci_email_email_domain.main.id
  name               = var.return_path_name
  description        = "${var.project}-${var.environment} return path for ${var.domain_name}"
  freeform_tags      = var.tags
}

resource "oci_email_sender" "main" {
  for_each       = toset(var.approved_senders)
  compartment_id = var.compartment_id
  email_address  = each.value
  freeform_tags  = var.tags

  depends_on = [oci_email_email_domain.main]
}
