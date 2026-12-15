variable "project" {
  description = "The name of the project."
  type        = string
}

variable "service" {
  description = "The name of the service (e.g., backend). The repository is named <project>-<service>."
  type        = string
}

variable "compartment_id" {
  description = "The OCID of the compartment where the repository will be created."
  type        = string
}

variable "repository_name" {
  description = "Overrides the repository name. May contain slashes to group repositories (e.g., myapp/backend). Must be unique within the tenancy's registry namespace."
  type        = string
  default     = null

  validation {
    condition     = var.repository_name == null || can(regex("^[a-z0-9]+([._/-][a-z0-9]+)*$", var.repository_name))
    error_message = "repository_name must be lowercase letters and digits, optionally separated by '.', '_', '-' or '/'."
  }
}

variable "is_public" {
  description = "Whether anyone can pull images from the repository without authenticating."
  type        = bool
  default     = false
}

variable "is_immutable" {
  description = "Whether image tags are immutable (a pushed tag can't be overwritten)."
  type        = bool
  default     = false
}

variable "readme_content" {
  description = "Markdown readme shown for the repository in the console."
  type        = string
  default     = null
}

variable "scan_images" {
  description = "Whether to scan the repository's images for vulnerabilities with OCI Vulnerability Scanning. Requires a tenancy policy allowing the scanning service to read repositories (see README)."
  type        = bool
  default     = false
}

variable "scan_image_count" {
  description = "How many of the most recently pushed images to scan when scan_images is true."
  type        = number
  default     = 1

  validation {
    condition     = var.scan_image_count >= 1
    error_message = "scan_image_count must be at least 1."
  }
}

variable "create_iam_user" {
  description = "Whether to create an IAM user, group and policy with push and pull access to this repository only. Generate the user's auth token in the console. IAM resources must be created in the tenancy's home region."
  type        = bool
  default     = false
}

variable "tenancy_ocid" {
  description = "The OCID of the tenancy. Required when create_iam_user is true; the user, group and policy are created at the tenancy root."
  type        = string
  default     = null
}

variable "iam_user_email" {
  description = "Email address of the IAM user. Required by some tenancies that use identity domains."
  type        = string
  default     = null
}

variable "tags" {
  description = "Free-form tags to apply to the repository and scanning resources."
  type        = map(string)
  default     = null
}
