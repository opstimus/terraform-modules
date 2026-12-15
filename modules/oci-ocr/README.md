# OCI Container Registry Module

## Description

Provisions an Oracle Cloud Infrastructure Container Registry (OCIR) repository, private by default, with optional immutable tags, a readme, and optional vulnerability scanning of pushed images.

The repository is named `<project>-<service>` unless you set `repository_name`.

This module doesn't create users, policies or auth tokens. For a CI user that pushes images, use the [`oci-iam-user`](../oci-iam-user) module with a `repos` policy, then generate an auth token for that user in the console (see the last example).

### Image URL

Images are addressed as `<registry-host>/<namespace>/<repository_name>:<tag>`. The `repository_path` output gives `<namespace>/<repository_name>`. The registry host depends on the region and realm, e.g. `fra.ocir.io` for Frankfurt in the commercial realm; use the host shown in the console for other realms.

## Requirements

| Name      | Version   |
|-----------|-----------|
| terraform | >= 1.3.0  |
| oci       | >= 8.0    |

## Providers

| Name | Version |
|------|---------|
| oci  | >= 8.0  |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project | The name of the project. | `string` | - | yes |
| service | The name of the service (e.g., backend). | `string` | - | yes |
| compartment_id | The OCID of the compartment where the repository will be created. | `string` | - | yes |
| repository_name | Overrides the repository name. May contain slashes (e.g., `myapp/backend`). Must be unique within the tenancy's registry namespace. | `string` | `"<project>-<service>"` | no |
| is_public | Whether anyone can pull images without authenticating. | `bool` | `false` | no |
| is_immutable | Whether image tags are immutable. | `bool` | `false` | no |
| readme_content | Markdown readme shown for the repository in the console. | `string` | `null` | no |
| scan_images | Whether to scan images for vulnerabilities with OCI Vulnerability Scanning. | `bool` | `false` | no |
| scan_image_count | How many of the most recently pushed images to scan. | `number` | `1` | no |
| tags | Free-form tags to apply to the repository and scanning resources. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| repository_id | The OCID of the repository. |
| repository_name | The name of the repository. |
| namespace | The tenancy's Object Storage namespace, used in the registry path. |
| repository_path | `<namespace>/<repository_name>`, to prefix with the registry host. |
| scan_target_id | The OCID of the vulnerability scan target, if scanning is enabled. |

## Vulnerability scanning

With `scan_images = true` the module creates a scan recipe and a scan target for the repository. The scanning service also needs a tenancy-level policy to read your repositories. Create it once per tenancy, in the home region:

```
Allow service vulnerability-scanning-service to read repos in tenancy
Allow service vulnerability-scanning-service to read compartments in tenancy
```

Vulnerability Scanning isn't available in every region or realm. Check that it is before enabling this.

## Usage examples

### Basic Usage Example

```hcl
module "registry" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-ocr?ref=oci-ocr/v<RELEASE>"

  project        = "myapp"
  service        = "backend"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"
}
```

### Immutable tags and scanning

```hcl
module "registry" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-ocr?ref=oci-ocr/v<RELEASE>"

  project        = "myapp"
  service        = "backend"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"

  is_immutable     = true
  scan_images      = true
  scan_image_count = 3
}
```

### With a CI user from `oci-iam-user`

```hcl
module "ci_user" {
  source    = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-iam-user?ref=oci-iam-user/v<RELEASE>"
  providers = { oci = oci.home }

  project      = "myapp"
  environment  = "prod"
  name         = "ci"
  tenancy_ocid = "ocid1.tenancy.oc1..exampleuniqueID"

  policy_statements = ["Allow group {group} to manage repos in compartment myapp"]
}

module "registry" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-ocr?ref=oci-ocr/v<RELEASE>"

  project        = "myapp"
  service        = "backend"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"
}

# Generate an auth token for the user in the console:
#   Identity → Users → myapp-prod-ci → Auth Tokens
# docker login <registry-host> -u '<namespace>/myapp-prod-ci' -p '<auth-token>'
# docker push <registry-host>/<repository_path>:<tag>
```

For pull-only access (e.g., a runtime user), use `read repos` instead of `manage repos`.
