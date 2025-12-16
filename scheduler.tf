locals {
  # Flatten the schedules to create a unique map key for each start and stop event
  start_schedules = {
    for idx, schedule in var.schedules : "${schedule.name}-start" => {
      schedule   = schedule
      action     = "start"
      cron_time  = schedule.start_time
    }
  }
  stop_schedules = {
    for idx, schedule in var.schedules : "${schedule.name}-stop" => {
      schedule   = schedule
      action     = "stop"
      cron_time  = schedule.stop_time
    }
  }
  
  all_schedules = merge(local.start_schedules, local.stop_schedules)
}

resource "aws_scheduler_schedule_group" "scheduler_group" {
  name = "ec2_auto_start_stop_group"
  tags = var.tags
}

resource "aws_scheduler_schedule" "ec2_schedule" {
  for_each = local.all_schedules

  name       = each.key
  group_name = aws_scheduler_schedule_group.scheduler_group.name
  
  flexible_time_window {
    mode = "OFF"
  }

  # Parse HH:MM to Cron (assuming daily). 
  # Cron format: min hour day_of_month month day_of_week year
  schedule_expression = "cron(${element(split(":", each.value.cron_time), 1)} ${element(split(":", each.value.cron_time), 0)} * * ? *)"
  
  schedule_expression_timezone = each.value.schedule.timezone

  target {
    arn      = aws_lambda_function.ec2_scheduler.arn
    role_arn = aws_iam_role.scheduler_role.arn

    input = jsonencode({
      action    = each.value.action
      tag_key   = each.value.schedule.tag_key
      tag_value = each.value.schedule.tag_value
    })
  }
}
