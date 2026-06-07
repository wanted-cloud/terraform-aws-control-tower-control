output "id" {
  description = "Composite identifier of the enabled control, formatted as `<target_identifier>,<control_identifier>` per the AWS provider. Use this value for `terraform import` operations."
  value       = aws_controltower_control.this.id
}

output "arn" {
  description = "ARN of the enabled control attachment. Computed by AWS Control Tower at create time."
  value       = aws_controltower_control.this.arn
}

output "target_identifier" {
  description = "OU ARN on which the control is enabled — pass-through of var.target_identifier."
  value       = aws_controltower_control.this.target_identifier
}

output "control_identifier" {
  description = "Control ARN enabled on the target OU — pass-through of var.control_identifier."
  value       = aws_controltower_control.this.control_identifier
}
