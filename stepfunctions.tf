resource "aws_sfn_state_machine" "orchestration" {
  name     = local.sfn_name
  role_arn = aws_iam_role.sfn_role.arn

  definition = jsonencode({
    Comment = "DBI Call Intelligence Orchestration. Batch-first."
    StartAt = "EnrichMetadata"
    States  = {
      EnrichMetadata = {
        Type     = "Task"
        Resource = "arn:${data.aws_partition.current.partition}:states:::lambda:invoke"
        Parameters = {
          FunctionName = aws_lambda_function.enricher.arn
          Payload.$    = "$"
        }
        ResultPath = "$.enrich"
        Next       = "StartTranscription"
      }

      StartTranscription = {
        Type = "Task"
        Resource = "arn:${data.aws_partition.current.partition}:states:::aws-sdk:transcribe:startTranscriptionJob"
        Parameters = {
          TranscriptionJobName.$ = "States.Format('call-{}', $.call_id)"
          LanguageCode.$         = "$.language_code"
          Media = {
            MediaFileUri.$ = "$.media_uri"
          }
          OutputBucketName = aws_s3_bucket.processed.bucket
          OutputKey.$      = "States.Format('${var.s3_processed_prefix}transcripts/{}/', $.call_id)"
        }
        ResultPath = "$.transcribe_start"
        Next       = "WaitForTranscription"
      }

      WaitForTranscription = {
        Type    = "Wait"
        Seconds = 10
        Next    = "GetTranscription"
      }

      GetTranscription = {
        Type     = "Task"
        Resource = "arn:${data.aws_partition.current.partition}:states:::aws-sdk:transcribe:getTranscriptionJob"
        Parameters = {
          TranscriptionJobName.$ = "States.Format('call-{}', $.call_id)"
        }
        ResultPath = "$.transcribe_get"
        Next       = "TranscriptionComplete?"
      }

      "TranscriptionComplete?" = {
        Type = "Choice"
        Choices = [
          {
            Variable     = "$.transcribe_get.TranscriptionJob.TranscriptionJobStatus"
            StringEquals = "COMPLETED"
            Next         = "NlpEnrichment"
          },
          {
            Variable     = "$.transcribe_get.TranscriptionJob.TranscriptionJobStatus"
            StringEquals = "FAILED"
            Next         = "FailState"
          }
        ]
        Default = "WaitForTranscription"
      }

      NlpEnrichment = {
        Type     = "Task"
        Resource = "arn:${data.aws_partition.current.partition}:states:::aws-sdk:comprehend:detectSentiment"
        Parameters = {
          LanguageCode.$ = "$.language_code"
          Text.$         = "$.transcript_text"
        }
        ResultPath = "$.nlp.sentiment"
        Next       = "SuccessState"
      }

      SuccessState = { Type = "Succeed" }
      FailState    = { Type = "Fail", Error = "TranscriptionFailed" }
    }
  })
}
