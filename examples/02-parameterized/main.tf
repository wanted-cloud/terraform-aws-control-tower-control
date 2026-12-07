terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

module "control" {
  source = "../.."

  # OU ARN of the Workloads OU.
  target_identifier = "arn:aws:organizations::111111111111:ou/o-aaaaaaaaaa/ou-cccc-dddddddd"

  # Illustrative parameterized control identifier. Replace with a real Control
  # Tower control that documents the parameter schema you intend to set — see
  # https://docs.aws.amazon.com/controltower/latest/userguide/controls.html for
  # the catalog. The shape below is what the AWS provider expects regardless of
  # which control you target.
  control_identifier = "arn:aws:controltower:us-east-1::control/AWS-GR_EXAMPLE_PARAMETERIZED"

  parameters = [
    {
      key   = "AllowedRegions"
      value = jsonencode(["us-east-1", "eu-west-1"])
    },
    {
      key   = "ExemptedActions"
      value = jsonencode(["iam:*", "support:*"])
    },
  ]
}
