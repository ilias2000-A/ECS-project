
variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "ecs-project"
}

variable "vpc_cidr" {
  description = "CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID for iliasali.co.uk"
  type        = string
}
