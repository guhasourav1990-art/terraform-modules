resource "aws_ecr_repository" "this" {
  #checkov:skip=CKV_AWS_136: Provider-managed encryption by default; a customer-managed key is a target.
  for_each = toset(var.repositories)

  name                 = var.include_environment_in_name ? "${var.name}/${var.environment}/${each.key}" : "${var.name}/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  tags                 = var.tags

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the last ${var.keep_last_images} images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = var.keep_last_images
      }
      action = { type = "expire" }
    }]
  })
}
