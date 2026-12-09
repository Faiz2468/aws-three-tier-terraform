output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = module.alb.alb_dns_name
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "db_endpoint" {
  description = "Connection endpoint of the database"
  value       = module.database.db_endpoint
}

output "autoscaling_group_name" {
  description = "Name of the auto scaling group"
  value       = module.compute.autoscaling_group_name
}