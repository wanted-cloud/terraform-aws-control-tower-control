locals {
  // Here you can define module metadata
  definitions = {
    tags = {
      ManagedBy             = "Terraform"
      "wanted-cloud:module" = "terraform-aws-control-tower-control"
      "wanted-cloud:tier"   = "T1.05"
    }
    validator_expressions = {
      // AWS Control Tower Control resource
      aws_controltower_control_target_identifier  = "^arn:aws[a-zA-Z-]*:organizations::[0-9]{12}:ou/o-[a-z0-9]{10,32}/ou-[a-z0-9]{4,32}-[a-z0-9]{8,32}$"
      aws_controltower_control_control_identifier = "^arn:aws[a-zA-Z-]*:controltower:[a-z0-9-]+::control/[A-Z0-9_-]+$"
      aws_controltower_control_parameters_key     = "^.+$"
    }
    validator_error_messages = {
      // AWS Control Tower Control resource
      aws_controltower_control_target_identifier  = "target_identifier must be a fully-qualified OU ARN of the form arn:aws:organizations::<account_id>:ou/o-<org_id>/ou-<xxxx>-<yyyyyyyy>. Note this is the OU ARN, not the OU id; build it from an OU id with arn:aws:organizations::$${account_id}:ou/$${org_id}/$${ou_id}."
      aws_controltower_control_control_identifier = "control_identifier must be a Control Tower control ARN of the form arn:aws:controltower:<region>::control/<CONTROL_NAME>. See https://docs.aws.amazon.com/controltower/latest/userguide/controls.html for the catalog of available control identifiers."
      aws_controltower_control_parameters_key     = "Each entry in parameters must declare a non-empty key string."
    }
  }
}
