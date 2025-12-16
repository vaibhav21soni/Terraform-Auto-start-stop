# Terraform EC2 Auto Start/Stop Module

This Terraform module automates the daily starting and stopping of Amazon EC2 instances based on user-defined schedules. It leverages **AWS Lambda** (Python 3.11) and **Amazon EventBridge Scheduler** to support **timezone-aware** scheduling, which solves the limitation of legacy EventBridge Rules (UTC only).

## Features

- **Multi-Schedule Support**: Define multiple distinct start/stop schedules in a single deployment.
- **Timezone Awareness**: Supports standard IANA timezones (e.g., `America/New_York`, `Asia/Tokyo`) using EventBridge Scheduler.
- **Filtering & Exclusions**:
  - Target instances using specific tags.
  - Global exclusion list for specific **Instance Types** (e.g., exclude `t2.micro` or GPU instances).
  - Global exclusion based on **Tags** (e.g., `NoSchedule = "true"`).
- **Cost Efficient**: Serverless architecture using Lambda and EventBridge.
- **Least Privilege**: IAM roles are scoped strictly to necessary EC2 and Logging permissions.

## Usage

```hcl
module "ec2_scheduler" {
  source = "./modules/ec2-auto-start-stop" # Update with your module source

  # Global Exclusions
  exclude_instance_types = ["t2.micro", "g4dn.xlarge"]
  exclude_tags = {
    "Maintenance" = "True"
    "NoSchedule"  = "True"
  }

  # Schedules
  schedules = [
    {
      name       = "office-hours-ny"
      tag_key    = "Schedule"
      tag_value  = "OfficeHours"
      start_time = "09:00" # 9 AM EST/EDT
      stop_time  = "17:00" # 5 PM EST/EDT
      timezone   = "America/New_York"
    },
    {
      name       = "nightly-batch-job"
      tag_key    = "Team"
      tag_value  = "DataScience"
      start_time = "02:00"
      stop_time  = "06:00"
      timezone   = "UTC"
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `schedules` | List of schedule objects. Each object requires `name`, `tag_key`, `tag_value`, `start_time` (HH:MM), `stop_time` (HH:MM), and `timezone`. | `list(object)` | `[]` | No |
| `exclude_instance_types` | List of EC2 instance types to always exclude from start/stop actions. | `list(string)` | `[]` | No |
| `exclude_tags` | Map of tags which, if present on an instance, will cause it to be ignored by the scheduler. | `map(string)` | `{}` | No |
| `tags` | Map of tags to apply to all resources created by this module (Lambda, IAM roles, Log Groups). | `map(string)` | `{}` | No |
| `lambda_runtime` | Python runtime for the Lambda function. | `string` | `"python3.11"` | No |
| `log_retention_days` | Days to retain CloudWatch logs for the Lambda function. | `number` | `14` | No |

## Outputs

| Name | Description |
|------|-------------|
| `lambda_function_arn` | The ARN of the created Lambda function. |
| `lambda_role_arn` | The ARN of the IAM role attached to the Lambda function. |
| `scheduler_role_arn` | The ARN of the IAM role used by EventBridge Scheduler. |

## Requirements

| Name | Version |
|------|---------|
| Terraform | `>= 1.0` |
| AWS Provider | `>= 4.0` |

## License

MIT
