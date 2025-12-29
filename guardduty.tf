resource "aws_guardduty_detector" "gd" {
  count  = var.enable_guardduty ? 1 : 0
  enable = true
}
