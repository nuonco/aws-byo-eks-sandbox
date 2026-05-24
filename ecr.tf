resource "aws_kms_key" "ecr" {
  description             = "ECR encryption key for ${var.nuon_id}"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = local.tags
}

resource "aws_kms_alias" "ecr" {
  name          = "alias/${var.nuon_id}-ecr"
  target_key_id = aws_kms_key.ecr.key_id
}

module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "2.4.0"

  create                                    = true
  create_repository                         = true
  create_repository_policy                  = true
  attach_repository_policy                  = false
  create_lifecycle_policy                   = false
  create_registry_replication_configuration = false

  repository_name                 = var.nuon_id
  repository_image_tag_mutability = "MUTABLE"
  repository_encryption_type      = "KMS"
  repository_kms_key              = aws_kms_key.ecr.arn
  repository_image_scan_on_push   = false
  repository_force_delete         = true

  tags = local.tags
}
