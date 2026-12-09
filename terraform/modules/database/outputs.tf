output "db_endpoint" {
  description = "Connection endpoint of the database"
  value       = aws_db_instance.this.endpoint
}

output "db_name" {
  description = "Name of the initial database"
  value       = aws_db_instance.this.db_name
}

output "db_security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.db.id
}