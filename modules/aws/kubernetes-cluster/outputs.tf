output "cluster_name" {
  description = "Cluster name."
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "API endpoint."
  value       = aws_eks_cluster.this.endpoint
}

output "workload_identity_issuer" {
  description = "Issuer URL used to give pods cloud roles."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}
