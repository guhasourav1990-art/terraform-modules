mock_provider "aws" {
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name             = "demo"
  environment      = "dev"
  allowed_subjects = ["repo:example-org/example-repo:ref:refs/heads/main"]
}

run "creates_a_role_with_exact_subjects" {
  command = plan

  assert {
    condition     = aws_iam_role.pipeline.name == "demo-dev-pipeline"
    error_message = "Role name must follow the naming rule."
  }

  assert {
    condition     = length(data.aws_iam_policy_document.trust.statement[0].condition) == 2
    error_message = "Trust must check both audience and subject."
  }
}

run "session_is_short_lived" {
  command = plan

  assert {
    condition     = aws_iam_role.pipeline.max_session_duration <= 3600
    error_message = "Sessions must be one hour or less."
  }
}

run "rejects_wildcard_subject" {
  command = plan

  variables {
    allowed_subjects = ["repo:example-org/*"]
  }

  expect_failures = [var.allowed_subjects]
}

run "rejects_empty_subjects" {
  command = plan

  variables {
    allowed_subjects = []
  }

  expect_failures = [var.allowed_subjects]
}

run "reuses_existing_provider" {
  command = plan

  variables {
    create_oidc_provider = false
    oidc_provider_arn    = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.ci) == 0
    error_message = "No provider should be created when reusing one."
  }
}
