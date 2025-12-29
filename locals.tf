locals {
  name_prefix = "${var.project_name}-${var.environment}"

  bucket_raw       = "${local.name_prefix}-raw"
  bucket_processed = "${local.name_prefix}-processed"
  bucket_logs      = "${local.name_prefix}-logs"

  kms_alias_main = "alias/${local.name_prefix}-kms"

  sfn_name = "${local.name_prefix}-orchestration"

  lambda_enricher_name = "${local.name_prefix}-enricher"

  athena_workgroup = "${local.name_prefix}-athena"
}
