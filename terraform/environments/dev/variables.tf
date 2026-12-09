variable "name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "three-tier-dev"
}

variable "ami_id" {
  description = "AMI ID for the app instances (placeholder is fine on MiniStack)"
  type        = string
  default     = "ami-0abcdef1234567890"
}

variable "db_password" {
  description = "Master password for the database (set via TF_VAR_db_password, never commit it)"
  type        = string
  sensitive   = true
}