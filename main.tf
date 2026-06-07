/*
 * # wanted-cloud/terraform-aws-control-tower-control
 *
 * Terraform building block enabling a single AWS Control Tower control (guardrail) on an organizational unit.
 */

resource "aws_controltower_control" "this" {
  target_identifier  = var.target_identifier
  control_identifier = var.control_identifier

  dynamic "parameters" {
    for_each = var.parameters
    content {
      key   = parameters.value.key
      value = parameters.value.value
    }
  }

  # NOTE: aws_controltower_control supports only create/update/delete timeouts
  # (no read) per the AWS provider schema (v5.x). Resource-type-keyed overrides
  # remain surfaced via var.metadata.resource_timeouts for cross-module
  # consistency. The resource is also non-taggable; see README "Gotchas".
  timeouts {
    create = try(local.metadata.resource_timeouts["aws_controltower_control"]["create"], local.metadata.resource_timeouts["default"]["create"])
    update = try(local.metadata.resource_timeouts["aws_controltower_control"]["update"], local.metadata.resource_timeouts["default"]["update"])
    delete = try(local.metadata.resource_timeouts["aws_controltower_control"]["delete"], local.metadata.resource_timeouts["default"]["delete"])
  }
}
