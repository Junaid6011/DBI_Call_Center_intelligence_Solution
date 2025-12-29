output "raw_bucket"       { value = aws_s3_bucket.raw.bucket }
output "processed_bucket" { value = aws_s3_bucket.processed.bucket }
output "logs_bucket"      { value = aws_s3_bucket.logs.bucket }

output "kms_key_arn" { value = aws_kms_key.main.arn }

output "state_machine_arn" { value = aws_sfn_state_machine.orchestration.arn }
output "lambda_name"       { value = aws_lambda_function.enricher.function_name }

output "glue_database"    { value = aws_glue_catalog_database.db.name }
output "athena_workgroup" { value = aws_athena_workgroup.wg.name }
