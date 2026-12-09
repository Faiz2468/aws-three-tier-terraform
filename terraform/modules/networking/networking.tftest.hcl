mock_provider "aws" {}

variables {
  name                = "test"
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
  app_subnet_cidrs    = ["10.0.11.0/24", "10.0.12.0/24"]
  db_subnet_cidrs     = ["10.0.21.0/24", "10.0.22.0/24"]
}

run "creates_three_subnet_tiers_across_two_azs" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "Expected 2 public subnets"
  }

  assert {
    condition     = length(aws_subnet.app) == 2
    error_message = "Expected 2 app subnets"
  }

  assert {
    condition     = length(aws_subnet.db) == 2
    error_message = "Expected 2 database subnets"
  }
}

run "db_route_table_has_no_internet_route" {
  command = apply

  assert {
    condition     = length(aws_route_table.db.route) == 0
    error_message = "The database route table must not route to the internet"
  }
}

run "vpc_has_dns_enabled" {
  command = plan

  assert {
    condition     = aws_vpc.this.enable_dns_support && aws_vpc.this.enable_dns_hostnames
    error_message = "VPC must have DNS support and hostnames enabled"
  }
}