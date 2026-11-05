mock_provider "aws" {}

variables {
  name         = "demo"
  environment  = "dev"
  repositories = ["api", "worker"]
}

run "creates_one_repository_per_image" {
  command = plan

  assert {
    condition     = length(aws_ecr_repository.this) == 2
    error_message = "Expected one repository per image."
  }
}

run "tags_are_immutable" {
  command = plan

  assert {
    condition     = alltrue([for r in aws_ecr_repository.this : r.image_tag_mutability == "IMMUTABLE"])
    error_message = "Image tags must be immutable."
  }
}

run "scan_on_push_is_on" {
  command = plan

  assert {
    condition     = alltrue([for r in aws_ecr_repository.this : r.image_scanning_configuration[0].scan_on_push])
    error_message = "Scan on push must be on."
  }
}

run "names_follow_the_convention" {
  command = plan

  assert {
    condition     = aws_ecr_repository.this["api"].name == "demo/dev/api"
    error_message = "Names must be <name>/<environment>/<image>."
  }
}

run "rejects_empty_repository_list" {
  command = plan

  variables {
    repositories = []
  }

  expect_failures = [var.repositories]
}
