mock_provider "aws" {}

variables {
  name                  = "test"
  vpc_id                = "vpc-12345678"
  db_subnet_ids         = ["subnet-aaaa1111", "subnet-bbbb2222"]
  app_security_group_id = "sg-12345678"
  password              = "TestPassw0rd123"
}

run "database_is_multi_az" {
  command = apply

  assert {
    condition     = aws_db_instance.this.multi_az == true
    error_message = "The database must be multi-AZ"
  }
}

run "database_is_encrypted" {
  command = apply

  assert {
    condition     = aws_db_instance.this.storage_encrypted == true
    error_message = "Database storage must be encrypted"
  }
}

run "database_is_not_public" {
  command = apply

  assert {
    condition     = aws_db_instance.this.publicly_accessible == false
    error_message = "The database must not be publicly accessible"
  }
}

run "database_keeps_backups" {
  command = apply

  assert {
    condition     = aws_db_instance.this.backup_retention_period >= 7
    error_message = "Backups must be retained for at least 7 days"
  }
}

run "db_security_group_allows_only_the_app_tier" {
  command = apply

  assert {
    condition     = try(length(one(aws_security_group.db.ingress).cidr_blocks), 0) == 0
    error_message = "The database security group must not allow any CIDR range"
  }

  assert {
    condition     = contains(one(aws_security_group.db.ingress).security_groups, "sg-12345678")
    error_message = "The database security group must allow the app security group as its source"
  }

  assert {
    condition     = one(aws_security_group.db.ingress).from_port == 5432
    error_message = "The database security group must only open the PostgreSQL port"
  }
}