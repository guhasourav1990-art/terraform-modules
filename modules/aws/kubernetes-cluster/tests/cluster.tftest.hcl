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
  name               = "demo"
  environment        = "dev"
  private_subnet_ids = ["subnet-a", "subnet-b"]
  kubernetes_version = "1.31"
}

run "api_endpoint_is_private" {
  command = plan

  assert {
    condition     = aws_eks_cluster.this.vpc_config[0].endpoint_public_access == false
    error_message = "API endpoint must not be public."
  }
}

run "secrets_are_encrypted" {
  command = plan

  assert {
    condition     = contains(aws_eks_cluster.this.encryption_config[0].resources, "secrets")
    error_message = "Kubernetes secrets must be encrypted with the cluster key."
  }

  assert {
    condition     = aws_kms_key.this.enable_key_rotation == true
    error_message = "Key rotation must be on."
  }
}

run "all_control_plane_logs_are_on" {
  command = plan

  assert {
    condition     = length(aws_eks_cluster.this.enabled_cluster_log_types) == 5
    error_message = "All five control-plane log types must be enabled."
  }
}

run "access_uses_the_api_not_the_config_map" {
  command = plan

  assert {
    condition     = aws_eks_cluster.this.access_config[0].authentication_mode == "API"
    error_message = "Cluster access must be managed through access entries."
  }
}

run "node_pool_scaling_is_passed_through" {
  command = plan

  variables {
    node_min     = 3
    node_max     = 6
    node_desired = 4
  }

  assert {
    condition     = aws_eks_node_group.default.scaling_config[0].max_size == 6
    error_message = "Scaling inputs must reach the node group."
  }
}

run "rejects_a_single_subnet" {
  command = plan

  variables {
    private_subnet_ids = ["subnet-a"]
  }

  expect_failures = [var.private_subnet_ids]
}
