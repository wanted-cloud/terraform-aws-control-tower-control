variable "target_identifier" {
  description = <<-EOT
    ARN of the organizational unit (OU) on which the Control Tower control is enabled.

    Format: `arn:aws:organizations::<account_id>:ou/o-<org_id>/ou-<xxxx>-<yyyyyyyy>`

    NOTE: This is the OU **ARN**, not the OU id. When the consumer has an OU id
    (e.g. `ou-aaaa-bbbbbbbb`), build the ARN at the root module:

        target_identifier = "arn:aws:organizations::$${var.management_account_id}:ou/$${var.org_id}/$${var.ou_id}"

    The root id (`r-xxxx`) is NOT a valid target for Control Tower controls;
    controls must be applied at the OU level.
  EOT
  type        = string

  validation {
    condition     = can(regex(local.metadata.validator_expressions["aws_controltower_control_target_identifier"], var.target_identifier))
    error_message = local.metadata.validator_error_messages["aws_controltower_control_target_identifier"]
  }
}

variable "control_identifier" {
  description = <<-EOT
    ARN of the AWS Control Tower control (a.k.a. guardrail) to enable on the
    target OU.

    Format: `arn:aws:controltower:<region>::control/<CONTROL_NAME>`

    Examples:
      - `arn:aws:controltower:us-east-1::control/AWS-GR_REGION_DENY`
      - `arn:aws:controltower:us-east-1::control/AWS-GR_RESTRICTED_COMMON_PORTS`

    The full catalog of available controls (with parameter schemas where
    applicable) lives at:
    https://docs.aws.amazon.com/controltower/latest/userguide/controls.html
  EOT
  type        = string

  validation {
    condition     = can(regex(local.metadata.validator_expressions["aws_controltower_control_control_identifier"], var.control_identifier))
    error_message = local.metadata.validator_error_messages["aws_controltower_control_control_identifier"]
  }
}

variable "parameters" {
  description = <<-EOT
    Optional parameters for parameterized Control Tower controls. Each entry is
    a `{ key, value }` pair where `value` is a **JSON-encoded string** per the
    AWS provider's expectation — wrap with `jsonencode(...)` when constructing
    structured values (lists, objects).

    Example (region-deny exclusion list):

        parameters = [
          {
            key   = "AllowedRegions"
            value = jsonencode(["us-east-1", "eu-west-1"])
          },
        ]

    Controls that do not accept parameters will fail at apply time if any
    entries are provided here. Consult the control's documentation to confirm
    parameter support and schema.
  EOT

  type = list(object({
    key   = string
    value = string
  }))
  default = []

  validation {
    condition = alltrue([
      for p in var.parameters :
      can(regex(local.metadata.validator_expressions["aws_controltower_control_parameters_key"], p.key))
    ])
    error_message = local.metadata.validator_error_messages["aws_controltower_control_parameters_key"]
  }
}
