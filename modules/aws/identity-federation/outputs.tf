output "role_id" {
  description = "ARN of the role the pipeline assumes."
  value       = aws_iam_role.pipeline.arn
}

output "role_name" {
  description = "Name of the role, for attaching permissions."
  value       = aws_iam_role.pipeline.name
}
