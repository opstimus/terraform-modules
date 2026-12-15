variable "project" {
  description = "The name of the project."
  type        = string
}

variable "environment" {
  description = "The environment (e.g., dev, prod)."
  type        = string
}

variable "name" {
  description = "The name of the user. The user and group are named <project>-<environment>-<name>."
  type        = string
}

variable "tenancy_ocid" {
  description = "The OCID of the tenancy. Users and groups are always created at the tenancy root."
  type        = string
}

variable "description" {
  description = "Description of the user. Defaults to \"<project>-<environment>-<name> user\"."
  type        = string
  default     = null
}

variable "email" {
  description = "Email address of the user. Required by some tenancies that use identity domains."
  type        = string
  default     = null
}

variable "policy_statements" {
  description = "IAM policy statements granted to the user's group. Use {group} as a placeholder for the group name, e.g. \"Allow group {group} to use email-family in compartment myapp\". No policy is created when empty."
  type        = list(string)
  default     = []
}

variable "policy_compartment_id" {
  description = "The OCID of the compartment the policy is attached to. Must be at or above every compartment the statements reference. Defaults to the tenancy."
  type        = string
  default     = null
}

variable "tags" {
  description = "Free-form tags to apply to the user, group and policy."
  type        = map(string)
  default     = null
}
