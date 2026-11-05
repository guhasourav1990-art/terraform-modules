resource "aws_sqs_queue" "dead_letter" {
  #checkov:skip=CKV_AWS_27: Service-managed encryption (SSE-SQS) is on; a customer-managed key is a target.
  name                      = "${var.name}-${var.environment}-dlq"
  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = true
  tags                      = var.tags
}

resource "aws_sqs_queue" "this" {
  #checkov:skip=CKV_AWS_27: Service-managed encryption (SSE-SQS) is on; a customer-managed key is a target.
  name                       = "${var.name}-${var.environment}"
  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds  = var.message_retention_seconds
  sqs_managed_sse_enabled    = true
  tags                       = var.tags

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dead_letter.arn
    maxReceiveCount     = var.max_receive_count
  })
}
