variable "name" {
  description = "Cluster name prefix."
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

variable "private_subnet_ids" {
  description = "Subnets for the control plane and nodes (at least two zones)."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Provide subnets in at least two zones."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, for example 1.31."
  type        = string
}

variable "node_min" {
  description = "Minimum nodes."
  type        = number
  default     = 2
}

variable "node_max" {
  description = "Maximum nodes."
  type        = number
  default     = 4
}

variable "node_desired" {
  description = "Desired nodes."
  type        = number
  default     = 2
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}

# AWS-specific optional inputs (outside the contract core)
variable "node_instance_types" {
  description = "Instance types for the managed node group."
  type        = list(string)
  default     = ["t3.large"]
}

variable "log_retention_days" {
  description = "Retention for control-plane logs."
  type        = number
  default     = 365
}
