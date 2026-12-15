# OCI Email Delivery Module

## Description

Provisions Oracle Cloud Infrastructure Email Delivery for a sending domain: an email domain, a DKIM signing key, approved senders, and an optional custom return path.

The SMTP user and its `email-family` policy are identity resources, which OCI only accepts in the tenancy's home region, so they live in the [`oci-iam-user`](../oci-iam-user) module (see the last example). Generate the SMTP credential for that user in the OCI console.

After applying, publish the DNS records from the `dkim_cname_record` and `return_path_cname_record` outputs. Also add an SPF TXT record for the domain (e.g., `v=spf1 include:rp.oracleemaildelivery.com ~all`, using the include for your region). DKIM moves from `CREATING` to `ACTIVE` once OCI detects the CNAME.

### Custom return path needs two applies

OCI rejects a custom return path until the domain's DKIM is `ACTIVE` (or the domain is verified), and DKIM only becomes active after its CNAME is published. Terraform can't wait for DNS, so on a new domain:

1. Apply with `enable_return_path = false` (the default).
2. Publish the `dkim_cname_record` in DNS and wait until the DKIM shows **Active** in the console.
3. Set `enable_return_path = true`, apply again, then publish the `return_path_cname_record`.

If you enable it on the first apply, the apply fails with `400-InvalidParameter ... should have an active DKIM`. The domain and DKIM are still created, so you can finish steps 2 and 3 from there.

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
| compartment_id | The OCID of the compartment where the email resources will be created. | `string` | - | yes |
| domain_name | The email domain to send from. Must be unique within the tenancy. | `string` | - | yes |
| description | Description of the email domain. | `string` | `"<project>-<environment> email domain"` | no |
| dkim_selector | DKIM selector name. Must be unique for the domain across all OCI regions. | `string` | `"<project>-<environment>"` | no |
| enable_return_path | Whether to create a custom return path for the email domain. Requires DKIM to be `ACTIVE` first (see above). | `bool` | `false` | no |
| return_path_name | Custom return path domain (a subdomain of `domain_name`). Null lets OCI generate one. | `string` | `null` | no |
| approved_senders | Email addresses to register as approved senders. | `list(string)` | `[]` | no |
| tags | Free-form tags to apply to the email resources. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| email_domain_id | The OCID of the email domain. |
| email_domain_name | The name of the email domain. |
| dkim_id | The OCID of the DKIM key. |
| dkim_cname_record | The DKIM CNAME record to publish (`name`, `value`). |
| return_path_cname_record | The return path CNAME record to publish (`name`, `value`). |
| approved_sender_ids | Map of approved sender email addresses to their OCIDs. |

## Usage examples

### Basic Usage Example

```hcl
module "email" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-email?ref=oci-email/v<RELEASE>"

  project        = "myapp"
  environment    = "prod"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"
  domain_name    = "example.com"

  approved_senders = ["noreply@example.com"]
}
```

### With custom DKIM selector and return path

```hcl
module "email" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-email?ref=oci-email/v<RELEASE>"

  project        = "myapp"
  environment    = "prod"
  compartment_id = "ocid1.compartment.oc1..exampleuniqueID"
  domain_name    = "example.com"

  dkim_selector      = "myapp-prod-fra-20261214"
  enable_return_path = true # only after DKIM is ACTIVE (second apply)
  return_path_name   = "bounce.example.com"

  approved_senders = ["noreply@example.com", "alerts@example.com"]
}
```

### With an SMTP user from `oci-iam-user`

```hcl
provider "oci" {
  region = "eu-frankfurt-1" # sending region
}

provider "oci" {
  alias  = "home"
  region = "us-ashburn-1" # tenancy home region
}

module "smtp_user" {
  source    = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-iam-user?ref=oci-iam-user/v<RELEASE>"
  providers = { oci = oci.home }

  project      = "myapp"
  environment  = "prod"
  name         = "smtp"
  tenancy_ocid = "ocid1.tenancy.oc1..exampleuniqueID"

  policy_statements = ["Allow group {group} to use email-family in compartment myapp"]
}

module "email" {
  source = "git::https://github.com/opstimus/terraform-modules.git//modules/oci-email?ref=oci-email/v<RELEASE>"

  project          = "myapp"
  environment      = "prod"
  compartment_id   = "ocid1.compartment.oc1..exampleuniqueID"
  domain_name      = "example.com"
  approved_senders = ["noreply@example.com"]
}

# SMTP host: smtp.email.<region>.oci.oraclecloud.com (port 587, STARTTLS)
# Username/password: generate in the console under
#   Identity → Users → myapp-prod-smtp → SMTP Credentials
```
