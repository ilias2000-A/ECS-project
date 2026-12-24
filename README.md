# ECS-project

# AWS ECS Fargate Flask Deployment

A DevOps project demonstrating how to containerise a Python Flask application using Docker and deploy it to AWS ECS Fargate using Terraform.

## Live Application

**Application URL:** http://ecs-project-alb-232725460.eu-west-2.elb.amazonaws.com

**Health endpoint:** [/health](http://ecs-project-alb-232725460.eu-west-2.elb.amazonaws.com/health)

## Architecture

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
             Flask Container
                    |
                    v
              Docker Image
                    |
                    v
              Amazon ECR
```

Infrastructure is provisioned and managed using Terraform.

## Technologies Used

- AWS ECS Fargate
- AWS ECR
- AWS Application Load Balancer
- AWS VPC and public subnets
- AWS IAM
- AWS CloudWatch
- Docker
- Python and Flask
- Terraform
- Git and GitHub

## Project Structure

```text
ECS-project/
│
├── app/
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
│
├── infra/
│   └── terraform/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── provider.tf
│       └── modules/
│           ├── vpc/
│           ├── ecr/
│           ├── ecs/
│           └── alb/
│
├── .gitignore
└── README.md
```

## Application Endpoints

| Endpoint | Description |
|---|---|
| `/` | Returns a welcome message |
| `/health` | Returns application health status |

Example homepage response:

```json
{
  "message": "Hello from my ECS DevOps project!"
}
```

Example health response:

```json
{
  "status": "ok"
}
```

## Deployment Process

### 1. Build the Docker image

```bash
docker build --platform linux/amd64 -t ecs-flask-app:v1 ./app
```

### 2. Authenticate with Amazon ECR

```bash
aws ecr get-login-password \
  --region eu-west-2 \
  --profile ecs-project | docker login \
  --username AWS \
  --password-stdin YOUR_ECR_REPOSITORY_URL
```

Replace `YOUR_ECR_REPOSITORY_URL` with your ECR repository URL.

### 3. Tag and push the image

```bash
docker tag ecs-flask-app:v1 YOUR_ECR_REPOSITORY_URL:latest

docker push YOUR_ECR_REPOSITORY_URL:latest
```

### 4. Deploy infrastructure using Terraform

```bash
cd infra/terraform

terraform init
terraform validate
terraform plan
terraform apply
```

Review the plan before applying infrastructure changes.

## AWS Infrastructure

Terraform provisions the following:

- VPC with two public subnets across separate availability zones.
- Internet Gateway and public routing.
- Amazon ECR repository.
- ECS cluster and Fargate task definition.
- ECS service running the Flask container.
- Application Load Balancer and target group.
- Security groups controlling traffic between the ALB and ECS tasks.
- CloudWatch log group for container logs.
- IAM execution role for ECS tasks.

## Security

- ECS tasks only accept application traffic from the ALB security group.
- The ALB accepts public HTTP traffic on port 80.
- ECS task execution uses an IAM role.
- Terraform state and environment secrets are excluded from Git.

**Note:** This project currently uses HTTP. HTTPS and a custom domain are potential future improvements.

## Future Improvements

- Configure HTTPS using AWS Certificate Manager.
- Connect a custom domain using Cloudflare or Route 53.
- Implement a CI/CD pipeline using GitHub Actions.
- Add automated Docker image builds and deployments.
- Move Terraform state to an encrypted remote S3 backend.

## Cost Considerations

AWS resources such as Application Load Balancers and running Fargate tasks incur ongoing charges.

Remember to destroy infrastructure when it is no longer required.

## Author

Built as a hands-on DevOps project to practise Docker, Terraform and AWS container deployment.