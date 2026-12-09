mock_provider "aws" {
  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:000000000000:loadbalancer/app/test/1234567890abcdef"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:000000000000:targetgroup/test/1234567890abcdef"
    }
  }
}

variables {
  name              = "test"
  vpc_id            = "vpc-12345678"
  public_subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222"]
}

run "alb_is_internet_facing_application_lb" {
  command = apply

  assert {
    condition     = aws_lb.this.load_balancer_type == "application" && aws_lb.this.internal == false
    error_message = "Expected an internet-facing application load balancer"
  }
}

run "alb_drops_invalid_headers" {
  command = apply

  assert {
    condition     = aws_lb.this.drop_invalid_header_fields == true
    error_message = "The ALB must drop invalid header fields"
  }
}

run "alb_security_group_only_opens_port_80" {
  command = apply

  assert {
    condition     = one(aws_security_group.alb.ingress).from_port == 80 && one(aws_security_group.alb.ingress).to_port == 80
    error_message = "The ALB security group must only open port 80"
  }
}

run "listener_forwards_to_target_group" {
  command = apply

  assert {
    condition     = one(aws_lb_listener.http.default_action).type == "forward"
    error_message = "The listener must forward traffic to the target group"
  }
}

run "target_group_has_health_check" {
  command = apply

  assert {
    condition     = one(aws_lb_target_group.app.health_check).path == "/"
    error_message = "The target group must health-check the configured path"
  }

  assert {
    condition     = one(aws_lb_target_group.app.health_check).unhealthy_threshold == 3
    error_message = "The target group must mark instances unhealthy after 3 failed checks"
  }
}