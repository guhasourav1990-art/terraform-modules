variable "name" {
  description = "Bucket name prefix. The full name is <name>-<environment>-<suffix>."
  type        = string
}

variable "environment" {
  description = "dev, stage or prod."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage or prod."
  }
}

variable "name_suffix" {
  description = "Short unique suffix (for example an account id fragment), because bucket names are global."
  type        = string
}

variable "kms_key_arn" {
  description = "Optional customer-managed key. When null, the bucket uses provider-managed encryption."
  type        = string
  default     = null
}

variable "noncurrent_version_expiry_days" {
  description = "Days to keep old object versions."
  type        = number
  default     = 90
}

variable "force_destroy" {
  description = "Allow deleting a non-empty bucket. Keep false outside dev."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}
