output "lambda_function_arn" {
  description = "The ARN of the Lambda function."
  value       = aws_lambda_function.ec2_scheduler.arn
}

output "scheduler_role_arn" {
  description = "The ARN of the IAM role used by EventBridge Scheduler."
  value       = aws_iam_role.scheduler_role.arn
}

output "lambda_role_arn" {
  description = "The ARN of the IAM role used by the Lambda function."
  value       = aws_iam_role.lambda_role.arn
}
