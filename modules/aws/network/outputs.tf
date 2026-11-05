output "network_id" {
  description = "Identifier of the network (VPC id)."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Subnets with internet-facing routes."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Subnets with no inbound internet route."
  value       = aws_subnet.private[*].id
}
