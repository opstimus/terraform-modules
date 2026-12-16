# OCI Container Registry Module

## Description

Provisions an Oracle Cloud Infrastructure Container Registry (OCIR) repository, private by default, with optional immutable tags, a readme, optional vulnerability scanning of pushed images, a policy that lets Container Instances pull images, and an optional IAM user that can push and pull images.

### Naming

| Resource | Name |
|----------|------|
| Repository | `<project>-<service>` |
| Container Instances pull policy | `<project>-<service>-ocir-policy` |
| Scan recipe / scan target | `<project>-<service>-scan-recipe` / `<project>-<service>-scan-target` |
| IAM user, group and policy | `<project>-<service>-ocir` |

### Container Instances pull policy

The module always creates a policy in `compartment_id` that lets OCI Container Instances in that compartment pull images:

```
Allow any-user to read repos in compartment id <compartment_id> where ALL {request.principal.type = 'computecontainerinstance'}
```

### IAM user for push and pull

With `create_iam_user = true` the module creates a user and a group in the `Default` identity domain, adds the user to the group, and creates a tenancy policy, all named `<project>-<service>-ocir`. The policy grants the group full access to repositories in `compartment_id` (push, pull, create and delete):

```
Allow group 'Default'/'<project>-<service>-ocir' to manage repos in compartment id <compartment_id>
```

The module doesn't generate the auth token. Create it in the console under **Identity → Domains → Default → Users → `<project>-<service>-ocir` → Auth Tokens**, then:

```sh
docker login <registry-host> -u '<docker_username output>' -p '<auth-token>'
docker push <registry-host>/<repository_path>:<tag>
```

IAM resources, including both policies, are only accepted in the tenancy's **home region**, so apply this module with a provider pointing at the home region.

### Image URL

Images are addressed as `<registry-host>/<namespace>/<project>-<service>:<tag>`. The `repository_path` output gives `<namespace>/<project>-<service>`. The registry host depends on the region and realm, e.g. `fra.ocir.io` for Frankfurt in the commercial realm; use the host shown in the console for other realms.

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
| service | The name of the service (e.g., backend). The repository is named `<project>-<service>`. | `string` | - | yes |
| compartment_id | The OCID of the compartment where the repository will be created. | `string` | - | yes |
| is_public | Whether anyone can pull images without authenticating. | `bool` | `false` | no |
| is_immutable | Whether image tags are immutable. | `bool` | `false` | no |
| readme_content | Markdown readme shown for the repository in the console. | `string` | `null` | no |
| scan_images | Whether to scan images for vulnerabilities with OCI Vulnerability Scanning. | `bool` | `false` | no |
| scan_image_count | How many of the most recently pushed images to scan. | `number` | `1` | no |
| create_iam_user | Whether to create an IAM user, group and policy with `manage repos` access in `compartment_id`. | `bool` | `false` | no |
| tenancy_ocid | The OCID of the tenancy. Required when `create_iam_user` is true. | `string` | `null` | no |
| iam_user_email | Email address of the IAM user. Required by some tenancies that use identity domains. | `string` | `null` | no |
| tags | Free-form tags to apply to the repository, scanning, policy and IAM resources. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| repository_id | The OCID of the repository. |
| repository_name | The name of the repository (`<project>-<service>`). |
| namespace | The tenancy's Object Storage namespace, used in the registry path. |
| repository_path | `<namespace>/<project>-<service>`, to prefix with the registry host. |
| scan_target_id | The OCID of the vulnerability scan target, if scanning is enabled. |
| iam_user_id | The OCID of the IAM user, if `create_iam_user` is true. |
| iam_user_name | The name of the IAM user, if `create_iam_user` is true. |
| docker_username | The `docker login` username (`<namespace>/<project>-<service>-ocir`), if `create_iam_user` is true. |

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
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-ocir?ref=oci-ocir/v<RELEASE>"

  project        = "myapp"
  service        = "backend"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"
}
```

### Immutable tags and scanning

```hcl
module "registry" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-ocir?ref=oci-ocir/v<RELEASE>"

  project        = "myapp"
  service        = "backend"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"

  is_immutable     = true
  scan_images      = true
  scan_image_count = 3
}
```

### With a push/pull IAM user

```hcl
module "registry" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-ocir?ref=oci-ocir/v<RELEASE>"

  project        = "myapp"
  service        = "backend"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"

  create_iam_user = true
  tenancy_ocid    = "ocid1.tenancy.oc1..exampleuniqueID"
}
```

Then generate an auth token for `myapp-backend-ocir` in the console and log in with the `docker_username` output.
