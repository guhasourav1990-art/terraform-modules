output "queue_url" {
  description = "URL producers and consumers use."
  value       = aws_sqs_queue.this.url
}

output "queue_arn" {
  description = "ARN of the queue, for use in IAM policies."
  value       = aws_sqs_queue.this.arn
}

output "dead_letter_queue_arn" {
  description = "ARN of the dead-letter queue. Alert on messages here."
  value       = aws_sqs_queue.dead_letter.arn
}
