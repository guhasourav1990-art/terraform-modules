variable "name" {
  description = "Queue name prefix."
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

variable "max_receive_count" {
  description = "Delivery attempts before a message moves to the dead-letter queue."
  type        = number
  default     = 5

  validation {
    condition     = var.max_receive_count >= 1
    error_message = "max_receive_count must be at least 1."
  }
}

variable "visibility_timeout_seconds" {
  description = "How long a received message is hidden from other consumers."
  type        = number
  default     = 60
}

variable "message_retention_seconds" {
  description = "How long messages are kept in the main queue."
  type        = number
  default     = 345600
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}
