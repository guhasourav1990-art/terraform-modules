variable "name" {
  description = "Prefix for repository names."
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

variable "repositories" {
  description = "Repositories to create, one per image."
  type        = list(string)

  validation {
    condition     = length(var.repositories) > 0
    error_message = "Provide at least one repository."
  }
}

variable "keep_last_images" {
  description = "How many images to keep per repository."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}
