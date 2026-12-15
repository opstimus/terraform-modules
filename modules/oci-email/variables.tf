variable "project" {
  description = "The name of the project."
  type        = string
}

variable "environment" {
  description = "The environment (e.g., dev, prod)."
  type        = string
}

variable "compartment_id" {
  description = "The OCID of the compartment where the email resources will be created."
  type        = string
}

variable "domain_name" {
  description = "The email domain to send from (e.g., example.com or mail.example.com). Must be unique within the tenancy."
  type        = string
}

variable "description" {
  description = "Description of the email domain. Defaults to \"<project>-<environment> email domain\"."
  type        = string
  default     = null
}

variable "dkim_selector" {
  description = "DKIM selector name. Must be unique for the domain across all OCI regions; Oracle recommends including the region (e.g., myapp-prod-fra-20261214). Defaults to \"<project>-<environment>\"."
  type        = string
  default     = null

  validation {
    condition     = var.dkim_selector == null || can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,62}$", var.dkim_selector))
    error_message = "dkim_selector must be 1-63 characters of letters, digits and hyphens, starting with a letter or digit."
  }
}

variable "enable_return_path" {
  description = "Whether to create a custom return path (bounce address) for the email domain. OCI only allows this once the domain's DKIM is ACTIVE, so on a new domain apply with false first, publish the DKIM CNAME, wait for it to become ACTIVE, then set true and apply again."
  type        = bool
  default     = false
}

variable "return_path_name" {
  description = "Custom return path domain (a subdomain of domain_name, e.g., bounce.example.com). Leave null to let OCI generate one."
  type        = string
  default     = null
}

variable "approved_senders" {
  description = "Email addresses to register as approved senders (e.g., [\"noreply@example.com\"])."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for s in var.approved_senders : can(regex("^[^@\\s]+@[^@\\s]+$", s))])
    error_message = "Each approved sender must be a valid email address."
  }
}

variable "tags" {
  description = "Free-form tags to apply to the email resources."
  type        = map(string)
  default     = null
}
