variable "name" {
  description = "Prefix for secret names."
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

variable "secret_names" {
  description = "Secrets to create as empty containers. Values are written out of band."
  type        = list(string)
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}

variable "recovery_window_days" {
  description = "Days a deleted secret can be recovered."
  type        = number
  default     = 30
}
