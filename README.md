<!-- BEGIN_TF_DOCS -->
# wanted-cloud/terraform-aws-control-tower-control

Terraform building block enabling a single AWS Control Tower control (guardrail) on an organizational unit.

## Table of contents

- [Requirements](#requirements)
- [Providers](#providers)
- [Variables](#inputs)
- [Outputs](#outputs)
- [Resources](#resources)
- [Usage](#usage)
- [Importing existing resources](#importing-existing-resources)
- [Gotchas](#gotchas)
- [Contributing](#contributing)

## Requirements

The following requirements are needed by this module:

- <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) (>= 1.9)

- <a name="requirement_aws"></a> [aws](#requirement\_aws) (5.100.0)

## Providers

The following providers are used by this module:

- <a name="provider_aws"></a> [aws](#provider\_aws) (5.100.0)

## Required Inputs

The following input variables are required:

### <a name="input_control_identifier"></a> [control\_identifier](#input\_control\_identifier)

Description: ARN of the AWS Control Tower control (a.k.a. guardrail) to enable on the  
target OU.

Format: `arn:aws:controltower:<region>::control/<CONTROL_NAME>`

Examples:
  - `arn:aws:controltower:us-east-1::control/AWS-GR_REGION_DENY`
  - `arn:aws:controltower:us-east-1::control/AWS-GR_RESTRICTED_COMMON_PORTS`

The full catalog of available controls (with parameter schemas where  
applicable) lives at:  
https://docs.aws.amazon.com/controltower/latest/userguide/controls.html

Type: `string`

### <a name="input_target_identifier"></a> [target\_identifier](#input\_target\_identifier)

Description: ARN of the organizational unit (OU) on which the Control Tower control is enabled.

Format: `arn:aws:organizations::<account_id>:ou/o-<org_id>/ou-<xxxx>-<yyyyyyyy>`

NOTE: This is the OU **ARN**, not the OU id. When the consumer has an OU id
(e.g. `ou-aaaa-bbbbbbbb`), build the ARN at the root module:

    target\_identifier = "arn:aws:organizations::${var.management\_account\_id}:ou/${var.org\_id}/${var.ou\_id}"

The root id (`r-xxxx`) is NOT a valid target for Control Tower controls;  
controls must be applied at the OU level.

Type: `string`

## Optional Inputs

The following input variables are optional (have default values):

### <a name="input_metadata"></a> [metadata](#input\_metadata)

Description: Metadata definitions for the module, this is optional construct allowing override of the module defaults defintions of validation expressions, error messages, resource timeouts and default tags.

Type:

```hcl
object({
    resource_timeouts = optional(
      map(
        object({
          create = optional(string, "30m")
          read   = optional(string, "5m")
          update = optional(string, "30m")
          delete = optional(string, "30m")
        })
      ), {}
    )
    tags                     = optional(map(string), {})
    validator_error_messages = optional(map(string), {})
    validator_expressions    = optional(map(string), {})
  })
```

Default: `{}`

### <a name="input_parameters"></a> [parameters](#input\_parameters)

Description: Optional parameters for parameterized Control Tower controls. Each entry is  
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

Type:

```hcl
list(object({
    key   = string
    value = string
  }))
```

Default: `[]`

## Outputs

The following outputs are exported:

### <a name="output_arn"></a> [arn](#output\_arn)

Description: ARN of the enabled control attachment. Computed by AWS Control Tower at create time.

### <a name="output_control_identifier"></a> [control\_identifier](#output\_control\_identifier)

Description: Control ARN enabled on the target OU — pass-through of var.control\_identifier.

### <a name="output_id"></a> [id](#output\_id)

Description: Composite identifier of the enabled control, formatted as `<target_identifier>,<control_identifier>` per the AWS provider. Use this value for `terraform import` operations.

### <a name="output_target_identifier"></a> [target\_identifier](#output\_target\_identifier)

Description: OU ARN on which the control is enabled — pass-through of var.target\_identifier.

## Resources

The following resources are used by this module:

- [aws_controltower_control.this](https://registry.terraform.io/providers/hashicorp/aws/5.100.0/docs/resources/controltower_control) (resource)

## Usage

> For more detailed examples navigate to `examples` folder of this repository.

This module is a Tier-1 (T1.05) Foundation building block in the wanted-cloud
AWS catalog. It wraps **one** `aws_controltower_control` per module instance
(single-resource shape). Consumers compose multiple instances at the root
module with `for_each` over a map of `(target_ou, control)` tuples — the
N-to-1 fanout lives at the root, never inside the building block.

Module was also published via Terraform Registry and can be used as a module from the registry.

```hcl
module "control" {
  source  = "wanted-cloud/control-tower-control/aws"
  version = "~> 0.1"

  target_identifier  = "arn:aws:organizations::111111111111:ou/o-aaaaaaaaaa/ou-aaaa-bbbbbbbb"
  control_identifier = "arn:aws:controltower:us-east-1::control/AWS-GR_REGION_DENY"
}
```

### Minimal — single guardrail on an OU

```hcl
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
```

## Importing existing resources

When a Control Tower control is already enabled out-of-band (console,
Landing Zone accelerator, click-ops), import it before the first
`terraform apply`. The import id is the composite
`<target_identifier>,<control_identifier>` (comma-separated, target first):

```bash
terraform import 'module.control.aws_controltower_control.this' \
  'arn:aws:organizations::111111111111:ou/o-aaaaaaaaaa/ou-aaaa-bbbbbbbb,arn:aws:controltower:us-east-1::control/AWS-GR_REGION_DENY'
```

After import, run `terraform plan` and reconcile any drift in `parameters`
before the next apply.

## Gotchas

Read these before applying in any organization that matters.

| # | Gotcha | Mitigation |
|---|---|---|
| 1 | **The control resource is non-taggable.** `aws_controltower_control` exposes no `tags` argument in the AWS provider schema, so this module deliberately omits `var.tags`. The module-identity `wanted-cloud:*` tags in `local.definitions.tags` are tracked only for catalog bookkeeping and are NOT applied to the resource. | Apply governance tags at the OU or member-account level instead (T1.01 / T1.02). |
| 2 | **AWS Control Tower must already be set up in the management account** before this module can succeed. Enabling a control on an OU that is not enrolled in a Control Tower landing zone returns `ResourceNotFoundException` at apply time. | Stand up Control Tower first via the AWS console or the Landing Zone Accelerator; this module assumes a healthy landing zone. |
| 3 | **`target_identifier` must be the OU ARN, not the OU id.** Passing `ou-aaaa-bbbbbbbb` directly fails the input validator. Build the ARN at the root module: `arn:aws:organizations::$${account_id}:ou/$${org_id}/$${ou_id}`. | Validator catches this at plan time with the exact ARN shape required. |
| 4 | **`control_identifier` is partition- and region-scoped.** The control ARN includes a region (`arn:aws:controltower:<region>::control/...`); using the wrong region for the partition (or a Control Tower home-region mismatch) fails at apply. | Confirm your Control Tower home region and use it consistently across all control ARNs. The validator covers shape, not region correctness. |
| 5 | **Some controls require organization-level prerequisites** (e.g. specific `enabled_policy_types`, AWS Config recorder in every account, CloudTrail trail in the management account). The module does NOT enforce these preconditions; failures surface as a runtime AWS error. | Enable required org features via T1.01 (`terraform-aws-organization`) before applying this module, and review the per-control prerequisites in the AWS Control Tower controls catalog. |
| 6 | **`parameters[*].value` must be a JSON-encoded string**, even for primitive types. Pass `jsonencode([...])` or `jsonencode({...})` from HCL; never a raw HCL list/object. | Variable description documents this explicitly with an example. |
| 7 | **Not every control accepts parameters.** Declaring `parameters` on a non-parameterized control fails at apply time with a provider error referring to the unsupported argument. | Consult the AWS Control Tower controls catalog before populating `var.parameters`; default `[]` is the right value for the majority of preventive guardrails. |
| 8 | **Disabling a control is asynchronous.** `terraform destroy` returns when the API call is accepted; the underlying state-machine takes several minutes to remove the guardrail's underlying CloudFormation/Service-Control resources. | Default delete timeout is 30m. Override via `var.metadata.resource_timeouts["aws_controltower_control"].delete` if your environment needs longer. |
| 9 | **Control Tower enrollment drift** — manually enabling/disabling the same control via the AWS console produces a perpetual `terraform plan` diff. | Either own the control here OR via console — not both. If a manual change happened, `terraform import` (or `terraform apply -refresh-only`) to reconcile state. |

## Contributing

_Contributions are welcomed and must follow [Code of Conduct](https://github.com/wanted-cloud/.github?tab=coc-ov-file) and common [Contributions guidelines](https://github.com/wanted-cloud/.github/blob/main/docs/CONTRIBUTING.md)._

> If you'd like to report security issue please follow [security guidelines](https://github.com/wanted-cloud/.github?tab=security-ov-file).
---
<sup><sub>_2025 &copy; All rights reserved - WANTED.solutions s.r.o._</sub></sup>
<!-- END_TF_DOCS -->
