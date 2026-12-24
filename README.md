# ECS-project

# AWS ECS Fargate Flask DevOps Project

A hands-on DevOps project demonstrating how to containerise, deploy and continuously deliver a Python Flask application to AWS ECS Fargate using Docker, Terraform and GitHub Actions.

The project includes modular Terraform infrastructure, an encrypted S3 remote state backend, automated application tests and a CI/CD pipeline using GitHub Actions with AWS OIDC authentication.

## Live Application

**Application URL:**
http://ecs-project-alb-232725460.eu-west-2.elb.amazonaws.com

**Health endpoint:**
http://ecs-project-alb-232725460.eu-west-2.elb.amazonaws.com/health

## Architecture

![alt text](image.png)

### Application Infrastructure

```text
                       Internet
                          |
                          v
              Application Load Balancer
                          |
                          v
                    Target Group
                          |
                          v
                    ECS Fargate
                          |
                          v
                    Flask App
                          |
                          v
                     Docker
                          |
                          v
                     Amazon ECR
```

### CI/CD Pipeline

```text
                  GitHub Repository
                          |
                          v
                    GitHub Actions
                          |
                          v
                 Install Dependencies
                          |
                          v
                  Run Pytest Tests
                          |
                          v
                  AWS OIDC Authentication
                          |
                          v
                  Build Docker Image
                          |
                          v
                   Push Image to ECR
                          |
                          v
               Register ECS Task Definition
                          |
                          v
                  Update ECS Service
                          |
                          v
                   ECS Fargate
```

GitHub Actions automatically runs the pipeline when changes are pushed to the `main` branch.

AWS authentication uses OpenID Connect (OIDC), avoiding long-lived AWS access keys in GitHub.

## Technologies Used

### AWS
- Amazon ECS Fargate
- Amazon ECR
- Application Load Balancer
- Amazon VPC
- Public subnets and Internet Gateway
- AWS IAM
- AWS CloudWatch
- Amazon S3

### DevOps and Development
- Terraform
- Docker
- Python
- Flask
- Gunicorn
- Pytest
- Git and GitHub
- GitHub Actions
- AWS CLI
- OpenID Connect (OIDC)

## Project Structure

```text
ECS-project/
│
├── app/
│   ├── app.py
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── requirements-dev.txt
│   └── tests/
│       └── test_app.py
│
├── infra/
│   └── terraform/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── provider.tf
│       ├── .terraform.lock.hcl
│       └── modules/
│           ├── vpc/
│           ├── ecr/
│           ├── ecs/
│           ├── alb/
│           └── github-oidc/
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── .gitignore
└── README.md
```

## Application Endpoints

The Flask application exposes two endpoints.

| Endpoint | Description |
|---|---|
| `/` | Returns a welcome message |
| `/health` | Returns application health status |

Homepage response:

```json
{
  "message": "Hello from my ECS DevOps project!"
}
```

Health response:

```json
{
  "status": "ok"
}
```

## Infrastructure Provisioning with Terraform

Terraform provisions and manages the AWS infrastructure using reusable modules.

The infrastructure includes:

- VPC with two public subnets across separate availability zones.
- Internet Gateway and public routing.
- Amazon ECR repository.
- ECS cluster and Fargate task definition.
- ECS service running the Flask application.
- Application Load Balancer and target group.
- Security groups controlling traffic between the ALB and ECS tasks.
- CloudWatch log group for container logs.
- IAM execution role for ECS tasks.
- GitHub Actions IAM role and OIDC identity provider.

### Terraform Remote State

Terraform state is stored remotely in Amazon S3 rather than relying solely on a local state file.

**S3 bucket:**
`ecs-project-terraform-state-906969953750`

**State key:**
`ecs-project/terraform.tfstate`

**AWS region:**
`eu-west-2`

Remote state configuration includes:

- S3 server-side encryption using AES256.
- S3 bucket versioning enabled.
- All four S3 public access block settings enabled.
- Native Terraform S3 state locking using `use_lockfile = true`.

This provides centralised state storage, version recovery and state locking.

### Terraform Commands

Navigate to the Terraform directory:

```bash
cd infra/terraform
```

Initialise Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Format Terraform files:

```bash
terraform fmt
```

Review infrastructure changes:

```bash
terraform plan
```

Apply approved infrastructure changes:

```bash
terraform apply
```

Always review the Terraform plan before applying changes.

**Important:** GitHub Actions manages application deployments and ECS task definition revisions. Terraform manages the underlying infrastructure and ignores task definition changes made by the deployment pipeline.

## CI/CD with GitHub Actions

The project uses GitHub Actions to automate application testing, Docker image creation and ECS deployment.

The workflow is triggered by pushes to the `main` branch.

### Pipeline Stages

1. Checkout the GitHub repository.
2. Set up Python 3.13.
3. Install application and test dependencies.
4. Run automated tests using Pytest.
5. Authenticate with AWS using GitHub OIDC.
6. Authenticate with Amazon ECR.
7. Build the Docker image for `linux/amd64`.
8. Push the image to Amazon ECR using the Git commit SHA as its image tag.
9. Register a new ECS task definition revision.
10. Update the ECS service and wait for deployment stability.

### AWS Authentication

