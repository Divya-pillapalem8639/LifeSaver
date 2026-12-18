# LifeSaver – Cloud-Based Blood Donor Management Platform

A cloud-deployed blood donor management application built using Python Flask, MySQL, Docker, Terraform and AWS, with automated CI/CD using GitHub Actions.

## 1. Project Overview

LifeSaver is a web-based blood donor management platform designed to simplify the process of finding suitable blood donors based on blood group and location.

The project demonstrates the practical implementation of cloud computing and DevOps concepts by deploying a three-tier application on AWS, containerizing application services using Docker, provisioning infrastructure using Terraform, and automating the build and deployment process using GitHub Actions.

**Project Focus:** Cloud Computing | AWS | DevOps | Infrastructure as Code | CI/CD

## 2. Problem Statement

Finding suitable blood donors during emergencies can be challenging due to the lack of an organized platform to search for available donors based on blood group and location.

Traditional methods often depend on personal contacts and social networks, which can delay the process.

LifeSaver aims to simplify donor discovery through a centralized platform where users can search for suitable blood donors.

### Project Objectives

- Develop a centralized blood donor management platform.
- Allow users to register as blood donors.
- Enable donor searches based on blood group and location.
- Develop REST APIs using Python Flask.
- Store donor information using MySQL.
- Deploy the application on AWS cloud infrastructure.
- Automate infrastructure provisioning using Terraform.
- Containerize application services using Docker.
- Implement CI/CD automation using GitHub Actions.
- Perform backend testing using Pytest.

## 3. Technology Stack

| Category | Technology |
|---|---|
| Programming Language | Python |
| Backend Framework | Flask |
| Frontend | HTML, CSS, JavaScript |
| Database | MySQL 8.4 |
| Web Server | Nginx |
| Application Server | Gunicorn |
| Cloud Platform | Amazon Web Services |
| Compute | Amazon EC2 |
| Networking | Amazon VPC |
| Infrastructure as Code | Terraform |
| Containerization | Docker |
| Container Management | Docker Compose |
| CI/CD | GitHub Actions |
| Authentication | GitHub Actions OIDC |
| Instance Management | AWS Systems Manager |
| Testing | Pytest |
| Version Control | Git and GitHub |

## 4. System Architecture

LifeSaver follows a three-tier application architecture consisting of the presentation tier, application tier and database tier.

### Application Architecture

**1. Presentation Tier**
- HTML, CSS and JavaScript.
- Nginx serves the frontend pages.
- Users interact with the application through a web browser.

**2. Application Tier**
- Python Flask handles application logic.
- REST APIs process frontend requests.
- Gunicorn runs the Flask application.

**3. Database Tier**
- MySQL 8.4 stores application data.
- Docker Compose manages the database container.
- A named Docker volume provides persistent database storage.

### AWS Architecture

- **Amazon VPC:** Provides the network environment.
- **Public Subnet:** Hosts the EC2 instance.
- **Internet Gateway:** Enables internet connectivity.
- **Security Group:** Controls network access.
- **Amazon EC2:** Hosts the Dockerized application.
- **AWS Systems Manager:** Provides secure instance access without SSH.
- **IAM:** Manages permissions for AWS resources and deployment.

The three application tiers are logically separated into services but currently run on the same EC2 instance.

### Architecture Diagram

```mermaid
flowchart TB
    U[User / Browser]

    subgraph AWS["AWS Cloud"]
        subgraph VPC["Amazon VPC"]
            subgraph EC2["Amazon EC2 Instance"]
                N[Nginx Frontend]
                B[Flask REST API<br/>Gunicorn]
                D[(MySQL 8.4)]
                V[(Docker Persistent Volume)]

                N --> B
                B --> D
                D --- V
            end
        end

        SSM[AWS Systems Manager]
    end

    G[GitHub Repository]
    A[GitHub Actions CI/CD]
    T[Terraform]

    U -->|HTTP| N
    SSM -.-> EC2
    G --> A
    A -->|OIDC Authentication<br/>and SSM Deployment| EC2
    T -->|Infrastructure Provisioning| AWS
```

## 5. AWS Infrastructure Provisioning Using Terraform

Terraform is used to provision and manage AWS infrastructure through Infrastructure as Code (IaC).

### Infrastructure Components

- VPC with CIDR block `10.0.0.0/16`.
- Public subnet with CIDR block `10.0.1.0/24`.
- Internet Gateway.
- Route table and public route.
- Security Group.
- Amazon EC2 instance.
- IAM role and instance profile.

### Benefits

- Infrastructure is defined through reusable configuration files.
- Infrastructure changes can be version-controlled.
- Resources can be managed consistently.
- Manual infrastructure configuration is reduced.

## 6. Docker Containerization

Docker is used to package and run application services in isolated containers.

### Application Services

| Service | Responsibility |
|---|---|
| Frontend | Serves frontend pages using Nginx |
| Backend | Runs Flask REST APIs using Gunicorn |
| Database | Stores application data using MySQL |

Docker Compose manages the services and their communication.

A named Docker volume is configured to preserve MySQL data across container recreation.

## 7. CI/CD Pipeline Using GitHub Actions

GitHub Actions automates the testing, Docker image building and deployment process.

### Pipeline Workflow

The pipeline contains three jobs:

**1. Run Python Tests**
- Sets up the Python environment.
- Installs project dependencies.
- Executes backend tests using Pytest.

**2. Build Docker Image**
- Configures Docker Buildx.
- Builds the backend Docker image.
- Verifies the image build process.

**3. Deploy to AWS EC2**
- Authenticates with AWS using OpenID Connect (OIDC).
- Uses AWS Systems Manager to execute deployment commands.
- Pulls the latest code from the GitHub repository.
- Rebuilds and starts Docker Compose services.
- Performs API health checks.

### Deployment Workflow

The deployment pipeline is configured to run when changes are pushed to the `develop` branch.

## 8. Security Implementation

Security practices implemented in LifeSaver include:

- IAM roles for AWS resource permissions.
- GitHub Actions OIDC authentication instead of long-lived AWS access keys in GitHub.
- AWS Systems Manager for instance access without opening SSH access.
- Security Group rules to restrict inbound network access.
- Environment variables for application configuration.
- A protected production environment configuration file.

## 9. Testing and Validation

Pytest is used to test the Flask backend.

### API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Checks backend availability |
| GET | `/api/db-health` | Checks database connectivity |
| POST | `/api/donors` | Handles donor registration |

### Testing Status

- Backend automated tests: 6 tests passed in the latest local test run.
- Backend health endpoint: Verified.
- Database connectivity endpoint: Verified.
- Docker image build: Verified.
- GitHub Actions CI/CD pipeline: Successful.
- End-to-end donor registration: Verified.

## 10. Challenges and Troubleshooting

Some technical challenges encountered during development include:

### 1. AWS Instance Access

**Challenge:** Managing EC2 access without exposing SSH access.

**Solution:** Configured AWS Systems Manager with an IAM instance role.

### 2. Automated AWS Authentication

**Challenge:** Avoiding long-lived AWS credentials in GitHub Actions.

**Solution:** Implemented GitHub Actions OIDC authentication with an IAM role.

### 3. Persistent Database Storage

**Challenge:** Preserving database data when containers are recreated.

**Solution:** Configured a named Docker volume for MySQL.

### 4. Database Migration Deployment

**Challenge:** The production backend container initially did not include the Alembic migration files.

**Progress:** Updated the backend Dockerfile to include the migrations directory and verified the updated image locally. The updated code was pushed to GitHub and the CI/CD workflow succeeded.


## 11. Future Enhancements

- Implement improved application logging and monitoring.
- Add automated database backup and recovery.
- Improve application availability and scalability.
- Implement role-based access control.
- Add automated security scanning to the CI/CD pipeline.
- Improve application performance and user experience.

## 📸 Project Screenshots

This section showcases the LifeSaver application, AWS infrastructure, Docker containerization, Terraform deployment, and CI/CD pipeline.

### 1. Application Screenshots

#### Home Page
![LifeSaver Homepage](docs/screenshots/homepage.png)

#### Donor Registration Page
![Donor Registration](docs/screenshots/donor-registration.png)

#### Find Donors Page
![Find Donors](docs/screenshots/find-donors.png)

#### Login Page
![Login Page](docs/screenshots/login.png)

#### User Dashboard
![User Dashboard](docs/screenshots/dashboard.png)

### 2. AWS Infrastructure

#### EC2 Instance
![EC2 Instance](docs/screenshots/ec2-instance.png)

#### VPC Configuration
![VPC Configuration](docs/screenshots/vpc-configuration.png)

#### Security Group Configuration
![Security Group](docs/screenshots/security-group.png)

### 3. Docker Containerization

#### Running Docker Containers
![Docker Containers](docs/screenshots/docker-containers.png)

### 4. Infrastructure as Code – Terraform

#### Terraform Execution Output
![Terraform Output](docs/screenshots/terraform-output.png)

### 5. CI/CD Pipeline – GitHub Actions

#### GitHub Actions Workflow
![GitHub Actions CI/CD Pipeline](docs/screenshots/github-actions.png)

### 6. API Health Check

#### Backend API Health Check
![API Health Check](docs/screenshots/api-health.png)
## 13. Learning Outcomes

Through this project, I gained practical experience in:

- AWS cloud infrastructure provisioning.
- Infrastructure as Code using Terraform.
- Docker and Docker Compose.
- CI/CD automation using GitHub Actions.
- IAM and OIDC authentication.
- AWS Systems Manager.
- REST API deployment.
- Linux server administration.
- Application troubleshooting and debugging.

## 14. Project Disclaimer

This project is developed for educational and portfolio purposes.

Only synthetic donor information should be used for development and testing. Real personal or medical information should not be exposed in public demonstrations.
