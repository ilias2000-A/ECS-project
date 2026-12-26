# ECS-project

# AWS ECS Fargate Flask DevOps Project

A hands-on DevOps project demonstrating how to containerise, deploy and continuously deliver a Python Flask application to AWS ECS Fargate using Docker, Terraform and GitHub Actions.

The project includes modular Terraform infrastructure, an encrypted S3 remote state backend, automated application tests and CI/CD pipelines using GitHub Actions with AWS OIDC authentication.

## Live Application

- **Application:** [https://iliasali.co.uk](https://iliasali.co.uk)
- **Health endpoint:** [https://iliasali.co.uk/health](https://iliasali.co.uk/health)
- **Alternate hostname:** [https://www.iliasali.co.uk](https://www.iliasali.co.uk)

The application is served over HTTPS through an AWS Application Load Balancer. HTTP requests are redirected to HTTPS.

## Architecture

### AWS application infrastructure

![AWS ECS architecture overview](docs/screenshots/architecture.png)

*Conceptual overview: the illustration includes aspirational least-privilege IAM and CloudWatch alarms. The current deployment uses CloudWatch logs, a single running Fargate task, and a Terraform role with broad permissions. ECR and S3 are regional services outside the VPC. HTTPS terminates at the ALB using ACM.*

```mermaid
flowchart TD
    U[Internet users] --> DNS[Cloudflare DNS]
    DNS -. DNS resolution .-> ALB
    ACM[ACM certificate] -. TLS .-> ALB
    subgraph VPC[VPC - eu-west-2]
      ALB[Public ALB - HTTPS 443]
      ALB --> TG[Target group - HTTP 5000]
      TG --> ECS[ECS Fargate - Flask and Gunicorn]
      S[Two public subnets across two AZs] -. Network placement .-> ECS
    end
    ECR[Amazon ECR] --> ECS
    ECS --> CW[CloudWatch Logs]
```

### Application CI/CD pipeline

```mermaid
flowchart TD
    A[Push to main branch] --> B[GitHub Actions]
    B --> C[Set up Python 3.13]
    C --> D[Install dependencies]
    D --> E[Run pytest tests]
    E --> F[Authenticate to AWS using OIDC]
    F --> G[Build Docker image for linux/amd64]
    G --> H[Push commit-tagged image to Amazon ECR]
    H --> I[Register new ECS task definition revision]
    I --> J[Update ECS service]
    J --> K[Wait for ECS service stability]
```

### Terraform infrastructure workflows

```mermaid
flowchart TD
    R[GitHub repository] --> W[Manual GitHub Actions workflow dispatch]
    W --> O[AWS authentication using GitHub OIDC]
    O --> V[Terraform fmt / init / validate]
    V --> P[Terraform plan]
    P --> A[Terraform apply workflow]
    P --> D[Terraform destroy workflow<br/>requires DESTROY confirmation]
    A --> AWS[AWS infrastructure]
    D --> AWS
    S3[Amazon S3 remote state<br/>main Terraform state] <--> V
    BOOT[Separate bootstrap Terraform state<br/>OIDC provider and Terraform role] --> O
```

The bootstrap configuration uses a separate state key so the Terraform execution role and GitHub OIDC provider are not managed by the main infrastructure destroy workflow. The S3 backend bucket and bootstrap state are separate from the main project state.

## Screenshots

### Application Demo

[Open the HTTPS application](https://iliasali.co.uk)

![Live Flask application](docs/screenshots/live-website.png)

> **Deployment status: Offline (intentionally decommissioned).**
>
> The application was successfully deployed with HTTPS
> before the AWS infrastructure was destroyed to minimise
> ongoing cloud costs. Screenshots below demonstrate
> the previously running application.

### Health check

[Open the health endpoint](https://iliasali.co.uk/health)

![Successful health check](docs/screenshots/health-check.png)

### Terraform Apply workflow

The manually triggered Terraform Apply workflow completed successfully.

![Terraform Apply workflow success](docs/screenshots/terraform-apply-success.jpeg)

### GitHub Actions application deployment

The application deployment workflow completed successfully.

![GitHub Actions deployment success](docs/screenshots/github-actions-deploy-success.jpeg)

An additional successful deployment run is included as supporting pipeline evidence.

![Earlier GitHub Actions deployment run](docs/screenshots/github-actions-deploy-earlier-run.jpeg)

## Technologies Used

### AWS
- Amazon ECS Fargate
- Amazon ECR
- Application Load Balancer
- AWS Certificate Manager (ACM)
- Amazon VPC
- Public subnets and Internet Gateway
- AWS IAM
- Amazon CloudWatch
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
- Cloudflare DNS

## Project Structure

```text
ECS-project/
├── app/
│   ├── app.py
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── requirements-dev.txt
│   └── tests/
│       └── test_app.py
├── infra/
│   └── terraform/
│       ├── bootstrap/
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
│           ├── domain/
│           └── github-oidc/
├── .github/
│   └── workflows/
│       ├── deploy.yml
│       ├── terraform-apply.yml
│       └── terraform-destroy.yml
├── docs/
│   └── screenshots/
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
- HTTPS listener using an ACM certificate, with HTTP redirected to HTTPS.
- Cloudflare DNS records for the application hostnames and certificate validation.
- Security groups controlling traffic between the ALB and ECS tasks.
- CloudWatch log group for container logs.
- IAM execution role for ECS tasks.
- GitHub Actions IAM role and OIDC identity provider.
- Separate Terraform execution role and bootstrap configuration for infrastructure workflows.

### Terraform Remote State

Terraform state is stored remotely in Amazon S3 rather than relying solely on a local state file.

- **S3 bucket:** `ecs-project-terraform-state-906969953750`
- **Main state key:** `ecs-project/terraform.tfstate`
- **Bootstrap state key:** `ecs-project/bootstrap/terraform.tfstate`
- **AWS region:** `eu-west-2`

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
terraform fmt -recursive
```

Review infrastructure changes:

```bash
terraform plan
```

Apply reviewed infrastructure changes:

```bash
terraform apply
```

Always review the Terraform plan before applying changes.

**Important:** GitHub Actions manages application deployments and ECS task definition revisions. Terraform manages the underlying infrastructure and is configured to ignore task definition changes made by the deployment pipeline.

### Terraform GitHub Actions workflows

- `terraform-apply.yml` is manually triggered from the GitHub Actions tab. It checks formatting, initialises and validates Terraform, creates a plan, and applies it.
- `terraform-destroy.yml` is manually triggered and requires the exact confirmation text `DESTROY`. It previews the destroy plan before running the destroy command.

**Warning:** The destroy workflow removes resources managed by the main Terraform state and can take the live application offline. Do not run it unless infrastructure destruction is intended. The separate bootstrap state and S3 backend bucket are not part of the main destroy workflow.

## CI/CD with GitHub Actions

The project uses GitHub Actions to automate application testing, Docker image creation and ECS deployment.

The workflow is triggered by pushes to the `main` branch.

### Pipeline Stages

1. Check out the GitHub repository.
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

GitHub Actions assumes an AWS IAM role using OpenID Connect (OIDC). This avoids storing long-lived AWS access keys in GitHub repository secrets.

The project keeps separate roles for application deployment and Terraform infrastructure workflows.

## Running the Application Locally

From the repository root, create and activate a Python virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install application and test dependencies:

```bash
pip install -r app/requirements-dev.txt
```

Run the automated tests:

```bash
python -m pytest app/tests/ -v
```

Run the Flask application locally:

```bash
python app/app.py
```

The application is then available at `http://localhost:5000` and the health endpoint at `http://localhost:5000/health`.

## Building the Docker Image Locally

From the repository root:

```bash
docker build --platform linux/amd64 -t ecs-flask-app:v1 ./app
```

Run the container:

```bash
docker run --rm -p 5000:5000 ecs-flask-app:v1
```

Test the endpoints:

```bash
curl http://localhost:5000
curl http://localhost:5000/health
```

## Security and Cost Considerations

- GitHub Actions uses OIDC role assumption instead of long-lived AWS access keys.
- ECS task ingress on port `5000` is restricted to the Application Load Balancer security group.
- HTTPS is enabled using AWS Certificate Manager.
- Terraform state is stored in a versioned, encrypted S3 bucket with public access blocked and state locking enabled.
- AWS resources such as the ALB, ECS Fargate tasks, NAT/network components if added, and data transfer may incur ongoing charges. Review AWS billing and remove resources when they are no longer required.

## Future Improvements

- Add private ECS subnets with NAT or VPC endpoints, depending on the desired network and cost model.
- Add container image vulnerability scanning.
- Add application metrics, dashboards and alarms.
- Add deployment rollback and blue/green deployment options.
- Tighten Terraform execution IAM permissions to the minimum required for the project.

## Project Repository

[GitHub: ilias2000-A/ECS-project](https://github.com/ilias2000-A/ECS-project)

## Terraform Destroy and Infrastructure Cleanup

The project demonstrates the complete infrastructure lifecycle, from automated provisioning and application deployment to controlled infrastructure destruction.

The Terraform Destroy workflow was successfully executed on 26 December 2026.

![Successful Terraform Destroy](docs/screenshots/terraform-destroy-success.png)

### Destruction Verification

- Amazon ECS cluster and services removed.
- Amazon ECR repository and container images removed.
- Application Load Balancer removed.
- Project VPC and subnets removed.
- ACM certificate removed.
- CloudWatch log group removed.
- Main Terraform state verified as empty.

### Retained Infrastructure

The encrypted S3 remote state backend and separate Terraform bootstrap configuration were retained to support future redeployment.

### Troubleshooting and Lessons Learned

The initial destruction workflow failed because the ECR repository contained Docker images. This was resolved by removing the remaining images and enabling `force_delete = true` in the Terraform ECR module for future destruction operations.

The application deployment workflow was also updated to prevent documentation-only changes from triggering unnecessary AWS deployments.