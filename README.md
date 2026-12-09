# aws-three-tier-terraform

![Terraform CI](https://github.com/Faiz2468/aws-three-tier-terraform/actions/workflows/ci.yml/badge.svg)

A three-tier AWS architecture written as reusable Terraform modules, tested with mocked providers, and checked by policy-as-code in CI. It runs locally against [MiniStack](https://github.com/ministackorg/ministack), a free AWS emulator, so it costs nothing to apply.

## Architecture

```
Internet
   |
   v
[ ALB ]  public subnets (2 AZs)
   |
   v
[ Auto Scaling Group ]  private app subnets (2 AZs, outbound via NAT)
   |
   v
[ RDS PostgreSQL, multi-AZ ]  private database subnets (no internet route)
```

| Module | Resources |
|---|---|
| `networking` | VPC, public/app/db subnets across 2 AZs, internet gateway, NAT gateway, route tables |
| `alb` | Application load balancer, target group with health check, HTTP listener, ALB security group |
| `compute` | Launch template, auto scaling group (min 2), app security group |
| `database` | Multi-AZ encrypted PostgreSQL, DB subnet group, DB security group |

## Security decisions

- Each tier only accepts traffic from the tier above it: the app security group allows only the ALB, and the database security group allows only the app tier.
- The database subnets have no route to the internet, and the database is not publicly accessible.
- Database storage and instance root volumes are encrypted.
- Instances require IMDSv2.
- The ALB drops invalid HTTP header fields.
- The database password is a sensitive variable with no default, supplied through `TF_VAR_db_password`, and is never committed.


## Run it locally

Requires Docker, Terraform >= 1.10 and a running MiniStack container.

```bash
docker run -d -p 4566:4566 -v /var/run/docker.sock:/var/run/docker.sock --name ministack ministackorg/ministack

cd terraform/environments/dev
export TF_VAR_db_password="choose-a-password"   # PowerShell: $env:TF_VAR_db_password = "..."
terraform init
terraform plan
terraform apply
```

The AWS provider in `providers.tf` points at `localhost:4566` with dummy credentials. If MiniStack is restarted, delete the local `terraform.tfstate` files before applying again, because the state will still list resources the emulator no longer has.

## Testing

Every push runs three layers of checks in GitHub Actions:

1. **Format and validate**: `terraform fmt -check` and `terraform validate`.
2. **Unit tests**: each module has a `.tftest.hcl` suite using a mocked AWS provider (17 tests in total), so they run without any infrastructure.
3. **Policy as code**: the dev plan is converted to JSON and checked against the [Conftest](https://www.conftest.dev/) rules in `policy/terraform.rego`. The rules block public databases, unencrypted database storage, instances without IMDSv2, and any security group that opens a port other than 80 or 443 to the internet.

Run the tests for one module locally:

```bash
cd terraform/modules/networking
terraform init
terraform test
```

## Design tradeoffs and limitations

- **Single NAT gateway.** One NAT keeps the demo cheap but is a single point of failure. A production setup would use one NAT gateway per AZ.
- **HTTP only.** The listener serves plain HTTP on port 80. Production would add an ACM certificate, an HTTPS listener and a redirect.
- **`skip_final_snapshot = true`.** This lets `terraform destroy` finish cleanly in a demo. Production databases should keep a final snapshot and enable deletion protection.
- **Placeholder AMI.** The AMI ID is a placeholder that MiniStack accepts. Real AWS needs a real AMI ID.
- **Emulator, not AWS.** MiniStack emulates the AWS APIs, so it proves the configuration is valid and wired correctly. It does not prove real-world behaviour such as instance health checks or NAT routing.
- **Local state.** State is stored locally. A team setup would use an S3 backend with locking.