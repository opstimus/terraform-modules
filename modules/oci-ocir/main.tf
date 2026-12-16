resource "oci_artifacts_container_repository" "main" {
  compartment_id = var.compartment_id
  display_name   = "${var.project}-${var.service}"
  is_public      = var.is_public
  is_immutable   = var.is_immutable
  freeform_tags  = var.tags

  dynamic "readme" {
    for_each = var.readme_content != null ? [1] : []
    content {
      content = var.readme_content
      format  = "TEXT_MARKDOWN"
    }
  }
}

resource "oci_vulnerability_scanning_container_scan_recipe" "main" {
  count          = var.scan_images ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = "${var.project}-${var.service}-scan-recipe"
  image_count    = var.scan_image_count
  freeform_tags  = var.tags

  scan_settings {
    scan_level = "STANDARD"
  }
}

resource "oci_vulnerability_scanning_container_scan_target" "main" {
  count                    = var.scan_images ? 1 : 0
  compartment_id           = var.compartment_id
  container_scan_recipe_id = oci_vulnerability_scanning_container_scan_recipe.main[0].id
  display_name             = "${var.project}-${var.service}-scan-target"
  description              = "Vulnerability scanning for ${var.project}-${var.service}"
  freeform_tags            = var.tags

  target_registry {
    compartment_id = var.compartment_id
    type           = "OCIR"
    repositories   = [oci_artifacts_container_repository.main.display_name]
  }
}

resource "oci_identity_policy" "ocir_policy" {
  count          = var.create_container_instance_policy ? 1 : 0
  compartment_id = var.compartment_id
  name           = "${var.project}-${var.service}-ocir-policy"
  description    = "OCIR Pull access to the container instances"
  freeform_tags  = var.tags

  statements = [
    "Allow any-user to read repos in compartment id ${var.compartment_id} where ALL {request.principal.type = 'computecontainerinstance'}"
  ]
}

resource "oci_identity_user" "main" {
  count          = var.create_iam_user ? 1 : 0
  compartment_id = var.tenancy_ocid
  name           = "${var.project}-${var.service}-ocir"
  description    = "Push and pull access to the ${var.project}-${var.service} container repository"
  email          = var.iam_user_email
  freeform_tags  = var.tags

  lifecycle {
    precondition {
      condition     = var.tenancy_ocid != null
      error_message = "tenancy_ocid is required when create_iam_user is true."
    }
  }
}

resource "oci_identity_group" "main" {
  count          = var.create_iam_user ? 1 : 0
  compartment_id = var.tenancy_ocid
  name           = "${var.project}-${var.service}-ocir"
  description    = "Push and pull access to the ${var.project}-${var.service} container repository"
  freeform_tags  = var.tags
}

resource "oci_identity_user_group_membership" "main" {
  count    = var.create_iam_user ? 1 : 0
  user_id  = oci_identity_user.main[0].id
  group_id = oci_identity_group.main[0].id
}

resource "oci_identity_policy" "main" {
  count          = var.create_iam_user ? 1 : 0
  compartment_id = var.tenancy_ocid
  name           = "${var.project}-${var.service}-ocir"
  description    = "Push and pull access to the ${var.project}-${var.service} container repository"
  freeform_tags  = var.tags

  statements = [
    "Allow group 'Default'/'${oci_identity_group.main[0].name}' to inspect repos in tenancy",
    "Allow group 'Default'/'${oci_identity_group.main[0].name}' to use repos in compartment id ${var.compartment_id} where target.repo.name = '${oci_artifacts_container_repository.main.display_name}'"
  ]
}
