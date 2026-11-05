output "endpoint" {
  description = "Host and port applications connect to."
  value       = aws_db_instance.this.endpoint
}

output "security_group_id" {
  description = "Security group attached to the database."
  value       = aws_security_group.this.id
}

output "master_secret_arn" {
  description = "Secrets Manager ARN holding the generated admin credentials."
  value       = try(aws_db_instance.this.master_user_secret[0].secret_arn, null)
}
