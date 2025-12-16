provider "aws" {
  region = "us-east-1"
}

module "ec2_scheduler" {
  source = "../../"

  schedules = [
    {
      name       = "office-hours"
      tag_key    = "Schedule"
      tag_value  = "OfficeHours"
      start_time = "09:00"
      stop_time  = "17:00"
      timezone   = "America/New_York"
    },
    {
      name       = "batch-processing"
      tag_key    = "Team"
      tag_value  = "DataScience"
      start_time = "02:00"
      stop_time  = "06:00"
      timezone   = "UTC"
    }
  ]

  exclude_instance_types = ["t2.micro"]
  exclude_tags = {
    "Maintenance" = "True"
  }
}

output "lambda_arn" {
  value = module.ec2_scheduler.lambda_function_arn
}
