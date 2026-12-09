variable "name" {
  description = "Name prefix for all database resources"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the database lives in"
  type        = string
}

variable "db_subnet_ids" {
  description = "IDs of the private database-tier subnets (two or more AZs)"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "ID of the app-tier security group (the only source allowed to reach the database)"
  type        = string
}

variable "engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = "16"
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Name of the initial database"
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Master username for the database"
  type        = string
  default     = "appadmin"
}

variable "password" {
  description = "Master password for the database (pass via TF_VAR_password, never commit it)"
  type        = string
  sensitive   = true
}

variable "multi_az" {
  description = "Whether to create a standby in a second AZ"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
}