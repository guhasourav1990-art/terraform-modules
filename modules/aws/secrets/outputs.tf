output "secret_ids" {
  description = "Map of secret name to secret ARN."
  value       = { for k, s in aws_secretsmanager_secret.this : k => s.arn }
}

output "key_id" {
  description = "Identifier of the encryption key."
  value       = aws_kms_key.this.key_id
}
