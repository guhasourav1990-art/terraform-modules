mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["zone-a", "zone-b", "zone-c"]
    }
  }

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:/network/demo-dev/flow"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/demo-dev-flow"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name        = "demo"
  environment = "dev"
  cidr        = "10.20.0.0/16"
  tags        = { team = "platform", cost-center = "demo" }
}

run "two_zones_gives_two_subnets_per_tier" {
  command = plan

  variables {
    zone_count = 2
  }

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Expected 2 public and 2 private subnets."
  }
}

run "three_zones_gives_three_subnets_per_tier" {
  command = plan

  variables {
    zone_count = 3
  }

  assert {
    condition     = length(aws_subnet.public) == 3 && length(aws_subnet.private) == 3
    error_message = "Expected 3 public and 3 private subnets."
  }
}

run "private_tier_has_no_internet_route" {
  command = apply

  assert {
    condition     = length([for r in aws_route_table.private.route : r if r.cidr_block == "0.0.0.0/0"]) == 0
    error_message = "Private route table must not contain a default route."
  }
}

run "flow_logs_capture_all_traffic" {
  command = plan

  assert {
    condition     = aws_flow_log.this.traffic_type == "ALL"
    error_message = "Flow logs must be on and capture all traffic."
  }
}

run "tags_follow_the_contract" {
  command = plan

  assert {
    condition     = aws_vpc.this.tags["environment"] == "dev" && aws_vpc.this.tags["team"] == "platform"
    error_message = "Caller tags and environment tag must be applied."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}

run "rejects_invalid_zone_count" {
  command = plan

  variables {
    zone_count = 5
  }

  expect_failures = [var.zone_count]
}
