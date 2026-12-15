# OCI IAM User Module

## Description

Provisions an Oracle Cloud Infrastructure IAM user with its own group and an optional policy for that group.

The module does not generate credentials (API keys, auth tokens, SMTP credentials, customer secret keys or console passwords). Create them in the OCI console under the user's details, so no secrets end up in Terraform state. The user keeps OCI's default capabilities, so every credential type is available.

The user, group and policy are named `<project>-<environment>-<name>`. Users and groups are always created at the tenancy root.

OCI only accepts identity changes in the tenancy's **home region**. If your default provider points at another region, pass a home-region provider to this module (see the examples).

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
| environment | The environment (e.g., dev, prod). | `string` | - | yes |
| name | The name of the user. | `string` | - | yes |
| tenancy_ocid | The OCID of the tenancy. | `string` | - | yes |
| description | Description of the user. | `string` | `"<project>-<environment>-<name> user"` | no |
| email | Email address of the user. Required by some tenancies that use identity domains. | `string` | `null` | no |
| policy_statements | Policy statements for the user's group. `{group}` is replaced with the group name. No policy is created when empty. | `list(string)` | `[]` | no |
| policy_compartment_id | Compartment the policy is attached to. Must be at or above every compartment the statements reference. | `string` | tenancy | no |
| tags | Free-form tags to apply to the user, group and policy. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| user_id | The OCID of the user. |
| user_name | The name of the user. |
| group_id | The OCID of the user's group. |
| group_name | The name of the user's group. |
| policy_id | The OCID of the policy, if one was created. |

## Usage examples

### Basic Usage Example

```hcl
provider "oci" {
  alias  = "home"
  region = "us-ashburn-1" # tenancy home region
}

module "user" {
  source    = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-iam-user?ref=oci-iam-user/v<RELEASE>"
  providers = { oci = oci.home }

  project      = "myapp"
  environment  = "prod"
  name         = "app"
  tenancy_ocid = "ocid1.tenancy.oc1..exampleuniqueID"
}
```

### User for OCI Email Delivery

```hcl
module "smtp_user" {
  source    = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-iam-user?ref=oci-iam-user/v<RELEASE>"
  providers = { oci = oci.home }

  project      = "myapp"
  environment  = "prod"
  name         = "smtp"
  tenancy_ocid = "ocid1.tenancy.oc1..exampleuniqueID"

  policy_statements = ["Allow group {group} to use email-family in compartment myapp"]
}
```

Then generate the SMTP credential in the console: **Identity → Users → `myapp-prod-smtp` → SMTP Credentials → Generate SMTP Credentials**.
