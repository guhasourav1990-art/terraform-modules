locals {
  tags         = merge(var.tags, { environment = var.environment })
  provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.ci[0].arn : var.oidc_provider_arn
}

resource "aws_iam_openid_connect_provider" "ci" {
  count          = var.create_oidc_provider ? 1 : 0
  url            = "https://${var.oidc_issuer_host}"
  client_id_list = [var.audience]
  tags           = local.tags
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_issuer_host}:aud"
      values   = [var.audience]
    }

    # exact match only: no StringLike, no wildcards
    condition {
      test     = "StringEquals"
      variable = "${var.oidc_issuer_host}:sub"
      values   = var.allowed_subjects
    }
  }
}

resource "aws_iam_role" "pipeline" {
  name                 = "${var.name}-${var.environment}-pipeline"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 3600
  tags                 = local.tags
}
