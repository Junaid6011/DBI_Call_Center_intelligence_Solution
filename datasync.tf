variable "datasync_agent_arn" {
  type        = string
  default     = ""
  description = "Activated DataSync agent ARN. Required if enable_datasync=true."
}

variable "datasync_source_nfs_server" {
  type        = string
  default     = ""
  description = "On-prem NFS server hostname or IP."
}

variable "datasync_source_nfs_path" {
  type        = string
  default     = "/"
  description = "On-prem NFS export path."
}

resource "aws_datasync_location_s3" "raw_target" {
  count         = var.enable_datasync ? 1 : 0
  s3_bucket_arn = aws_s3_bucket.raw.arn
  subdirectory  = "/${trim(var.s3_raw_prefix, "/")}"

  s3_config {
    bucket_access_role_arn = aws_iam_role.datasync_role[0].arn
  }
}

resource "aws_iam_role" "datasync_role" {
  count = var.enable_datasync ? 1 : 0
  name  = "${local.name_prefix}-datasync-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "datasync.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "datasync_policy" {
  count = var.enable_datasync ? 1 : 0
  name  = "${local.name_prefix}-datasync-policy"
  role  = aws_iam_role.datasync_role[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["s3:PutObject", "s3:GetBucketLocation", "s3:ListBucket", "s3:GetObject", "s3:AbortMultipartUpload"]
        Resource = [aws_s3_bucket.raw.arn, "${aws_s3_bucket.raw.arn}/*"]
      },
      {
        Effect = "Allow"
        Action = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey", "kms:DescribeKey"]
        Resource = [aws_kms_key.main.arn]
      }
    ]
  })
}

resource "aws_datasync_location_nfs" "onprem_source" {
  count           = var.enable_datasync ? 1 : 0
  server_hostname = var.datasync_source_nfs_server
  subdirectory    = var.datasync_source_nfs_path

  on_prem_config {
    agent_arns = [var.datasync_agent_arn]
  }
}

resource "aws_datasync_task" "nfs_to_s3_raw" {
  count                    = var.enable_datasync ? 1 : 0
  name                     = "${local.name_prefix}-nfs-to-s3-raw"
  source_location_arn      = aws_datasync_location_nfs.onprem_source[0].arn
  destination_location_arn = aws_datasync_location_s3.raw_target[0].arn

  options {
    verify_mode            = "ONLY_FILES_TRANSFERRED"
    overwrite_mode         = "NEVER"
    preserve_deleted_files = "PRESERVE"
    transfer_mode          = "CHANGED"
  }
}
