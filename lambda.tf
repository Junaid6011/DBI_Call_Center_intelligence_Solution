data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/.build/enricher.zip"

  source {
    content  = <<-PY
      import json

      def handler(event, context):
          # Generic placeholder.
          # Expected: event contains s3 bucket/key for raw call audio and metadata.
          return {
              "statusCode": 200,
              "message": "enricher placeholder",
              "input": event
          }
    PY
    filename = "app.py"
  }
}

resource "aws_lambda_function" "enricher" {
  function_name = local.lambda_enricher_name
  role          = aws_iam_role.lambda_role.arn
  handler       = "app.handler"
  runtime       = var.lambda_runtime

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  timeout     = var.lambda_timeout_seconds
  memory_size = var.lambda_memory_mb

  environment {
    variables = {
      RAW_BUCKET       = aws_s3_bucket.raw.bucket
      PROCESSED_BUCKET = aws_s3_bucket.processed.bucket
      RAW_PREFIX       = var.s3_raw_prefix
      PROCESSED_PREFIX = var.s3_processed_prefix
      KMS_KEY_ARN      = aws_kms_key.main.arn
    }
  }
}
