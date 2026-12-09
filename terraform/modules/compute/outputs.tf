output "app_security_group_id" {
  description = "ID of the app-tier security group"
  value       = aws_security_group.app.id
}

output "autoscaling_group_name" {
  description = "Name of the auto scaling group"
  value       = aws_autoscaling_group.app.name
}

output "launch_template_id" {
  description = "ID of the launch template"
  value       = aws_launch_template.app.id
}