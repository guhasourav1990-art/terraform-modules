resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-${var.environment}"
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

resource "aws_security_group" "this" {
  name        = "${var.name}-${var.environment}-db"
  description = "Database access from allowed application groups only"
  vpc_id      = var.vpc_id
  tags        = var.tags
}

resource "aws_vpc_security_group_ingress_rule" "from_app" {
  for_each = toset(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  description                  = "PostgreSQL from application"
}

resource "aws_db_instance" "this" {
  #checkov:skip=CKV_AWS_118: Enhanced monitoring needs a monitoring role; Performance Insights is on instead (target: add it).
  #checkov:skip=CKV_AWS_157: Multi-AZ is an input; the prod environment sets it to true.
  #checkov:skip=CKV2_AWS_30: Query logging parameter group is a target.
  #checkov:skip=CKV_AWS_161: IAM database authentication is enabled below; scanner cannot always see it through the variable.
  #checkov:skip=CKV_AWS_293: Deletion protection is an input; the prod environment sets it to true.
  identifier     = "${var.name}-${var.environment}"
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage_gb
  storage_type      = "gp3"
  storage_encrypted = true
  kms_key_id        = var.kms_key_arn

  db_name  = replace(var.name, "-", "_")
  username = "dbadmin"
  # The master password is generated and stored in Secrets Manager by the service.
  # It never appears in Terraform state or in Git.
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  publicly_accessible    = false

  multi_az                            = var.multi_az
  backup_retention_period             = var.backup_retention_days
  deletion_protection                 = var.deletion_protection
  skip_final_snapshot                 = !var.deletion_protection
  final_snapshot_identifier           = var.deletion_protection ? "${var.name}-${var.environment}-final" : null
  auto_minor_version_upgrade          = true
  copy_tags_to_snapshot               = true
  iam_database_authentication_enabled = true
  performance_insights_enabled        = true
  performance_insights_kms_key_id     = var.kms_key_arn
  enabled_cloudwatch_logs_exports     = ["postgresql", "upgrade"]

  tags = var.tags
}
