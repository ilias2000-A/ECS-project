
data "aws_caller_identity" "current" {}

# Reference the existing GitHub OIDC provider.
# We will import it into this separate Terraform state.
resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]
}

# Dedicated role for Terraform GitHub Actions workflows.
resource "aws_iam_role" "terraform" {
  name = "ecs-project-terraform-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }

        Action = "sts:AssumeRoleWithWebIdentity"

        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            "token.actions.githubusercontent.com:sub" = "repo:ilias2000-A@293134407/ECS-project@1497895639:ref:refs/heads/main"
          }
        }
      }
    ]
  })
}

# Initial permissions for Terraform infrastructure management.
resource "aws_iam_role_policy_attachment" "terraform" {
  role       = aws_iam_role.terraform.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
