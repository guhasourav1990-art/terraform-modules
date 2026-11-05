variable "name" {
  description = "Role name prefix."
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

variable "allowed_subjects" {
  description = "Exact CI identities allowed to assume the role, e.g. repo:my-org/my-repo:ref:refs/heads/main. Wildcards are rejected."
  type        = list(string)

  validation {
    condition     = length(var.allowed_subjects) > 0 && alltrue([for s in var.allowed_subjects : !strcontains(s, "*")])
    error_message = "Provide at least one subject and do not use wildcards."
  }
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}

# AWS-specific optional inputs (outside the contract core)
variable "create_oidc_provider" {
  description = "Create the account's OIDC provider for the CI issuer. Set false if one already exists."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "Existing provider ARN, used when create_oidc_provider is false."
  type        = string
  default     = null
}

variable "oidc_issuer_host" {
  description = "CI token issuer host."
  type        = string
  default     = "token.actions.githubusercontent.com"
}

variable "audience" {
  description = "Expected token audience."
  type        = string
  default     = "sts.amazonaws.com"
}
