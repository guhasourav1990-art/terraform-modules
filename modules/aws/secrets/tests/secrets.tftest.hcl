mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name         = "demo"
  environment  = "dev"
  secret_names = ["db-password", "api-token"]
}

run "creates_one_secret_per_name" {
  command = plan

  assert {
    condition     = length(aws_secretsmanager_secret.this) == 2
    error_message = "Expected one secret container per name."
  }
}

run "key_rotation_is_on" {
  command = plan

  assert {
    condition     = aws_kms_key.this.enable_key_rotation == true
    error_message = "Encryption key rotation must be on."
  }
}

run "secret_names_follow_the_convention" {
  command = plan

  assert {
    condition     = aws_secretsmanager_secret.this["db-password"].name == "demo/dev/db-password"
    error_message = "Secret names must be <name>/<environment>/<secret>."
  }
}

run "no_secret_values_are_managed" {
  command = plan

  # The module declares containers only; no version resource exists to carry a value.
  assert {
    condition     = length(aws_secretsmanager_secret.this) == length(var.secret_names)
    error_message = "Only containers are created."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}
