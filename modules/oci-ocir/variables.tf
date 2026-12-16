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

variable "create_container_instance_policy" {
  description = "Whether to create the policy that lets Container Instances in compartment_id pull images. It covers the whole compartment, so create it once per compartment: true on one module call, false on the rest."
  type        = bool
  default     = true
}

variable "create_iam_user" {
  description = "Whether to create an IAM user, group and policy with manage access to repositories in compartment_id (push and pull, plus create and delete). OCIR doesn't allow pushing with narrower access. Generate the user's auth token in the console. IAM resources must be created in the tenancy's home region."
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
  description = "Free-form tags to apply to the repository, scanning, policy and IAM resources."
  type        = map(string)
  default     = null
}
