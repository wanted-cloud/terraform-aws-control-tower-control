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

  # OU ARN — built from `arn:aws:organizations::<management_account_id>:ou/o-<org_id>/<ou_id>`.
  target_identifier = "arn:aws:organizations::111111111111:ou/o-aaaaaaaaaa/ou-aaaa-bbbbbbbb"

  # Preventive guardrail denying all activity in regions other than the control's allow-list.
  control_identifier = "arn:aws:controltower:us-east-1::control/AWS-GR_REGION_DENY"
}
