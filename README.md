# DBI Call Intelligence. AWS Terraform Blueprint (Batch-first)

This repo provisions a secure, auditable AWS foundation for a call intelligence platform.

High-level flow:
On-prem call recordings (WAV + metadata XML) → Ingestion (DataSync / Transfer) → S3 Raw (evidence) → Step Functions + Lambda → Transcribe + NLP enrichment → S3 Processed → Glue Data Catalog → Athena → Dashboards (QuickSight).

## What this Terraform deploys

### Storage and encryption
- S3 buckets:
  - Raw bucket (immutable evidence pattern via versioning)
  - Processed bucket (transcripts + features)
  - Logs bucket (audit and governance logs)
- KMS CMK used for encryption at rest (S3, Athena results, CloudTrail)

### Orchestration and processing
- Lambda placeholder function (replace with real pipeline code)
- Step Functions state machine (template that calls Lambda, Transcribe, Comprehend)
- EventBridge schedule trigger for batch runs

### Analytics foundation
- Glue Database + crawler for processed zone discovery
- Athena WorkGroup with encrypted query results

### Governance and security (toggles)
- CloudTrail (optional)
- AWS Config (optional)
- GuardDuty (optional)
- Monthly budget (optional)

### Optional ingestion scaffolding
- DataSync AWS-side resources (optional)
  - Note: DataSync Agent is installed and activated on-prem. Terraform cannot create the agent VM.
  - Once you have the Agent ARN and NFS/SMB details, enable `enable_datasync=true`.

## Prerequisites
- Terraform >= 1.6
- AWS credentials with permissions to create IAM, S3, KMS, Lambda, Step Functions, Glue, Athena, and optional governance services
- If using DataSync: activated on-prem DataSync Agent ARN

## Quick start

1. Initialize
```bash
terraform init
```

2. Create a `terraform.tfvars`
```hcl
aws_region   = "me-central-1"
environment  = "dev"
project_name = "dbi-call-intelligence"

enable_cloudtrail = true
enable_config     = true
enable_guardduty  = true
enable_budgets    = true

enable_eventbridge_schedule      = true
eventbridge_schedule_expression  = "rate(15 minutes)"

# DataSync (optional)
enable_datasync = false
# datasync_agent_arn          = "arn:aws:datasync:..."
# datasync_source_nfs_server  = "10.0.0.10"
# datasync_source_nfs_path    = "/exports/calls"
```

3. Plan and apply
```bash
terraform plan
terraform apply
```

## Notes
- QuickSight is intentionally not provisioned here due to account-level setup and identity dependencies.
- For strict immutable evidence, consider S3 Object Lock for the raw bucket (requires bucket creation with Object Lock enabled).
