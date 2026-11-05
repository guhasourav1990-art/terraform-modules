data "aws_caller_identity" "current" {}

locals {
  tags = merge(var.tags, { environment = var.environment })
}

data "aws_iam_policy_document" "key" {
  #checkov:skip=CKV_AWS_111: in a key policy "*" means this key only (AWS default root-delegation statement)
  #checkov:skip=CKV_AWS_356: in a key policy "*" means this key only
  #checkov:skip=CKV_AWS_109: root delegation to IAM is the AWS default; use is then governed by IAM policies
  # Account administrators manage the key through IAM. Access to use it is granted by IAM policy.
  statement {
    sid       = "EnableIamPolicies"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_kms_key" "this" {
  description             = "${var.name}-${var.environment} secrets"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = data.aws_iam_policy_document.key.json
  tags                    = local.tags
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.name}-${var.environment}-secrets"
  target_key_id = aws_kms_key.this.key_id
}

resource "aws_secretsmanager_secret" "this" {
  #checkov:skip=CKV2_AWS_57: automated rotation needs a per-secret rotation function; it is a documented target, see contracts/secrets.md
  for_each = toset(var.secret_names)

  name                    = "${var.name}/${var.environment}/${each.value}"
  kms_key_id              = aws_kms_key.this.arn
  recovery_window_in_days = var.recovery_window_days
  tags                    = local.tags
}
