mock_provider "aws" {}

variables {
  name        = "orders"
  environment = "dev"
  vpc_id      = "vpc-0123456789abcdef0"
  subnet_ids  = ["subnet-aaaa1111", "subnet-bbbb2222"]
}

run "storage_is_encrypted" {
  command = plan

  assert {
    condition     = aws_db_instance.this.storage_encrypted == true
    error_message = "Storage must be encrypted."
  }
}

run "database_is_never_public" {
  command = plan

  assert {
    condition     = aws_db_instance.this.publicly_accessible == false
    error_message = "The database must not be publicly accessible."
  }
}

run "password_is_managed_by_the_service" {
  command = plan

  assert {
    condition     = aws_db_instance.this.manage_master_user_password == true
    error_message = "The master password must be service-managed so it never reaches state."
  }
}

run "dev_defaults_are_cheap" {
  command = plan

  assert {
    condition     = aws_db_instance.this.multi_az == false && aws_db_instance.this.deletion_protection == false
    error_message = "Dev defaults: single zone, no deletion protection."
  }
}

run "prod_settings_are_honoured" {
  command = plan

  variables {
    environment           = "prod"
    multi_az              = true
    deletion_protection   = true
    backup_retention_days = 14
  }

  assert {
    condition = (
      aws_db_instance.this.multi_az == true &&
      aws_db_instance.this.deletion_protection == true &&
      aws_db_instance.this.skip_final_snapshot == false &&
      aws_db_instance.this.backup_retention_period == 14
    )
    error_message = "Prod must be multi-zone, protected, with a final snapshot and longer backups."
  }
}

run "only_allowed_groups_get_ingress" {
  command = plan

  variables {
    allowed_security_group_ids = ["sg-app1111"]
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.from_app) == 1
    error_message = "One ingress rule per allowed group."
  }
}

run "no_groups_means_no_ingress" {
  command = plan

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.from_app) == 0
    error_message = "With no allowed groups there must be no ingress."
  }
}

run "rejects_a_single_subnet" {
  command = plan

  variables {
    subnet_ids = ["subnet-aaaa1111"]
  }

  expect_failures = [var.subnet_ids]
}
