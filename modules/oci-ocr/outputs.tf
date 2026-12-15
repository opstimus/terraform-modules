output "repository_id" {
  description = "The OCID of the repository."
  value       = oci_artifacts_container_repository.main.id
}

output "repository_name" {
  description = "The name of the repository."
  value       = oci_artifacts_container_repository.main.display_name
}

output "namespace" {
  description = "The tenancy's Object Storage namespace, used in the registry path."
  value       = oci_artifacts_container_repository.main.namespace
}

output "repository_path" {
  description = "The image path without the registry host (<namespace>/<repository_name>). Prefix it with the regional registry host, e.g. fra.ocir.io/<repository_path>:<tag>."
  value       = "${oci_artifacts_container_repository.main.namespace}/${oci_artifacts_container_repository.main.display_name}"
}

output "scan_target_id" {
  description = "The OCID of the vulnerability scan target, if scanning is enabled."
  value       = var.scan_images ? oci_vulnerability_scanning_container_scan_target.main[0].id : null
}
