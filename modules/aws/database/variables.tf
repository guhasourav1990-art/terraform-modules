variable "name" {
  description = "Database identifier prefix."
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

variable "vpc_id" {
  description = "Network the database lives in (from the network module)."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the database (from the network module)."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Provide at least two subnets in different zones."
  }
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect (for example the application's)."
  type        = list(string)
  default     = []
}

variable "instance_class" {
  description = "Instance size."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage_gb" {
  description = "Initial storage in GB."
  type        = number
  default     = 20
}

variable "engine_version" {
  description = "PostgreSQL major.minor version."
  type        = string
  default     = "16.4"
}

variable "multi_az" {
  description = "Standby in a second zone. Use true in prod."
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Days of automated backups."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_days >= 1
    error_message = "Backups must be kept at least one day."
  }
}

variable "deletion_protection" {
  description = "Block deletion. Use true in prod."
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "Optional customer-managed key for storage and Performance Insights. When null, provider-managed keys are used."
  type        = string
  default     = null
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}
