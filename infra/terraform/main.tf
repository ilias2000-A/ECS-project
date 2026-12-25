
module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "ecs-flask-app"
}

module "ecs" {
  source = "./modules/ecs"

  project_name          = var.project_name
  aws_region            = "eu-west-2"
  ecr_repository_url    = module.ecr.repository_url
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  alb_target_group_arn  = module.alb.target_group_arn
}

module "alb" {
  source = "./modules/alb"

  project_name      = var.project_name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = module.domain.certificate_arn
}
module "github_oidc" {
  source = "./modules/github-oidc"

  project_name           = var.project_name
  github_repository      = "ilias2000-A/ECS-project"
  aws_region             = "eu-west-2"
  ecr_repository_arn     = module.ecr.repository_arn
  ecs_execution_role_arn = module.ecs.ecs_execution_role_arn
  ecs_cluster_name       = module.ecs.ecs_cluster_name
  ecs_service_name       = "${var.project_name}-service"
  task_definition_family = "${var.project_name}-task"
}

module "domain" {
  source = "./modules/domain"

  domain_name        = "iliasali.co.uk"
  cloudflare_zone_id = var.cloudflare_zone_id
}

# DNS record for the root domain
resource "cloudflare_dns_record" "apex" {
  zone_id = var.cloudflare_zone_id
  name    = "iliasali.co.uk"
  content = module.alb.alb_dns_name
  type    = "CNAME"
  ttl     = 1
  proxied = false
}

# DNS record for the www subdomain
resource "cloudflare_dns_record" "www" {
  zone_id = var.cloudflare_zone_id
  name    = "www.iliasali.co.uk"
  content = module.alb.alb_dns_name
  type    = "CNAME"
  ttl     = 1
  proxied = false
}
