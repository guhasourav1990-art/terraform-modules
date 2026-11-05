mock_provider "aws" {
  mock_resource "aws_sqs_queue" {
    defaults = {
      arn = "arn:aws:sqs:eu-west-1:123456789012:mock-queue"
    }
  }
}

variables {
  name        = "orders"
  environment = "dev"
}

run "names_follow_the_convention" {
  command = plan

  assert {
    condition     = aws_sqs_queue.this.name == "orders-dev" && aws_sqs_queue.dead_letter.name == "orders-dev-dlq"
    error_message = "Queue names must be <name>-<environment> and <name>-<environment>-dlq."
  }
}

run "both_queues_are_encrypted" {
  command = plan

  assert {
    condition     = aws_sqs_queue.this.sqs_managed_sse_enabled && aws_sqs_queue.dead_letter.sqs_managed_sse_enabled
    error_message = "Both queues must be encrypted at rest."
  }
}

run "redrive_uses_the_configured_attempts" {
  command = apply

  variables {
    max_receive_count = 3
  }

  assert {
    condition     = jsondecode(aws_sqs_queue.this.redrive_policy).maxReceiveCount == 3
    error_message = "Redrive policy must use max_receive_count."
  }
}

run "rejects_zero_attempts" {
  command = plan

  variables {
    max_receive_count = 0
  }

  expect_failures = [var.max_receive_count]
}
