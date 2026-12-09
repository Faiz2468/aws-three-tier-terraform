variable "name" {
  description = "Name prefix for all compute resources"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the app instances live in"
  type        = string
}

variable "app_subnet_ids" {
  description = "IDs of the private app-tier subnets the auto scaling group launches into"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ID of the ALB security group (the only source allowed to reach the app tier)"
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the ALB target group to register instances with"
  type        = string
}

variable "target_port" {
  description = "Port the app listens on"
  type        = number
  default     = 80
}

variable "ami_id" {
  description = "AMI ID for the app instances"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the app instances"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of instances in the auto scaling group"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of instances in the auto scaling group"
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Desired number of instances in the auto scaling group"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
}