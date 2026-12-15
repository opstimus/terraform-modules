locals {
  name = coalesce(var.repository_name, "${var.project}-${var.service}")
}

resource "oci_artifacts_container_repository" "main" {
  compartment_id = var.compartment_id
  display_name   = local.name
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
  display_name   = "${local.name}-scan-recipe"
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
  display_name             = "${local.name}-scan-target"
  description              = "Vulnerability scanning for ${local.name}"
  freeform_tags            = var.tags

  target_registry {
    compartment_id = var.compartment_id
    type           = "OCIR"
    repositories   = [oci_artifacts_container_repository.main.display_name]
  }
}
