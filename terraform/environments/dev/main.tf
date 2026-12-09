locals {
  tags = {
    Project     = "aws-three-tier-terraform"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

module "networking" {
  source = "../../modules/networking"

  name                = var.name
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
  app_subnet_cidrs    = ["10.0.11.0/24", "10.0.12.0/24"]
  db_subnet_cidrs     = ["10.0.21.0/24", "10.0.22.0/24"]
  tags                = local.tags
}

module "alb" {
  source = "../../modules/alb"

  name              = var.name
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  tags              = local.tags
}

module "compute" {
  source = "../../modules/compute"

  name                  = var.name
  vpc_id                = module.networking.vpc_id
  app_subnet_ids        = module.networking.app_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn
  ami_id                = var.ami_id
  tags                  = local.tags
}

module "database" {
  source = "../../modules/database"

  name                  = var.name
  vpc_id                = module.networking.vpc_id
  db_subnet_ids         = module.networking.db_subnet_ids
  app_security_group_id = module.compute.app_security_group_id
  password              = var.db_password
  tags                  = local.tags
}