mock_provider "aws" {
  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-0123456789abcdef0"
    }
  }
}

variables {
  name                  = "test"
  vpc_id                = "vpc-12345678"
  app_subnet_ids        = ["subnet-aaaa1111", "subnet-bbbb2222"]
  alb_security_group_id = "sg-12345678"
  target_group_arn      = "arn:aws:elasticloadbalancing:us-east-1:000000000000:targetgroup/test/1234567890abcdef"
  ami_id                = "ami-0abcdef1234567890"
}

run "launch_template_requires_imdsv2" {
  command = apply

  assert {
    condition     = aws_launch_template.app.metadata_options[0].http_tokens == "required"
    error_message = "Instances must require IMDSv2"
  }
}

run "root_volume_is_encrypted" {
  command = apply

  assert {
    condition     = aws_launch_template.app.block_device_mappings[0].ebs[0].encrypted == "true"
    error_message = "The root volume must be encrypted"
  }
}

run "asg_uses_elb_health_checks" {
  command = apply

  assert {
    condition     = aws_autoscaling_group.app.health_check_type == "ELB"
    error_message = "The auto scaling group must use ELB health checks"
  }
}

run "asg_keeps_two_instances_minimum" {
  command = apply

  assert {
    condition     = aws_autoscaling_group.app.min_size >= 2
    error_message = "The auto scaling group needs at least 2 instances for high availability"
  }
}