resource "aws_cloudwatch_event_rule" "schedule" {
  count               = var.enable_eventbridge_schedule ? 1 : 0
  name                = "${local.name_prefix}-schedule"
  schedule_expression = var.eventbridge_schedule_expression
}

data "aws_iam_policy_document" "assume_events" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { type = "Service", identifiers = ["events.amazonaws.com"] }
  }
}

resource "aws_iam_role" "events_to_sfn" {
  count              = var.enable_eventbridge_schedule ? 1 : 0
  name               = "${local.name_prefix}-events-to-sfn"
  assume_role_policy = data.aws_iam_policy_document.assume_events.json
}

data "aws_iam_policy_document" "events_to_sfn_doc" {
  statement {
    actions   = ["states:StartExecution"]
    resources = [aws_sfn_state_machine.orchestration.arn]
  }
}

resource "aws_iam_policy" "events_to_sfn_policy" {
  count  = var.enable_eventbridge_schedule ? 1 : 0
  name   = "${local.name_prefix}-events-to-sfn-policy"
  policy = data.aws_iam_policy_document.events_to_sfn_doc.json
}

resource "aws_iam_role_policy_attachment" "events_to_sfn_attach" {
  count      = var.enable_eventbridge_schedule ? 1 : 0
  role       = aws_iam_role.events_to_sfn[0].name
  policy_arn = aws_iam_policy.events_to_sfn_policy[0].arn
}

resource "aws_cloudwatch_event_target" "schedule_target" {
  count    = var.enable_eventbridge_schedule ? 1 : 0
  rule     = aws_cloudwatch_event_rule.schedule[0].name
  arn      = aws_sfn_state_machine.orchestration.arn
  role_arn = aws_iam_role.events_to_sfn[0].arn

  input = jsonencode({ mode = "batch" })
}
