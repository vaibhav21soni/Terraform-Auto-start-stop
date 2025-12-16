variable "schedules" {
  description = "List of schedules for starting and stopping EC2 instances."
  type = list(object({
    name       = string
    tag_key    = string
    tag_value  = string
    start_time = string # HH:MM
    stop_time  = string # HH:MM
    timezone   = string
  }))
  default = []
}

variable "exclude_instance_types" {
  description = "List of EC2 instance types to exclude from auto start/stop."
  type        = list(string)
  default     = []
}

variable "exclude_tags" {
  description = "Map of tags to exclude EC2 instances from auto start/stop (e.g., { 'NoSchedule' = 'true' })."
  type        = map(string)
  default     = {}
}

variable "lambda_runtime" {
  description = "Runtime for the Lambda function."
  type        = string
  default     = "python3.11"
}

variable "log_retention_days" {
  description = "Number of days to retain CloudWatch logs."
  type        = number
  default     = 14
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
