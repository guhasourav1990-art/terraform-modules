variable "name" {
  description = "Network name prefix."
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

variable "cidr" {
  description = "Address space for the whole network."
  type        = string
}

variable "zone_count" {
  description = "Number of availability zones to spread across (2 or 3)."
  type        = number
  default     = 2

  validation {
    condition     = contains([2, 3], var.zone_count)
    error_message = "zone_count must be 2 or 3."
  }
}

variable "tags" {
  description = "Cost and ownership tags applied to every resource."
  type        = map(string)
  default     = {}
}

# AWS-specific optional input (outside the contract core)
variable "flow_log_kms_key_arn" {
  description = "Customer-managed key for the flow-log group. Null keeps the default service-side encryption; set it for regulated environments."
  type        = string
  default     = null
}

variable "flow_log_retention_days" {
  description = "Retention for VPC flow logs."
  type        = number
  default     = 365
}
