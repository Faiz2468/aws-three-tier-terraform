variable "name" {
  description = "Name prefix for all ALB resources"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the ALB lives in"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets the ALB is placed in"
  type        = list(string)
}

variable "target_port" {
  description = "Port the app instances listen on"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "HTTP path the target group uses for health checks"
  type        = string
  default     = "/"
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
}