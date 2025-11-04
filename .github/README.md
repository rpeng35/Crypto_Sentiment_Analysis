# GitHub Actions Terraform Deployment

This repository includes automated Terraform deployment using GitHub Actions.

## Workflow Overview

The workflow (`terraform.yml`) provides three main jobs:

1. **terraform-check** - Runs on pull requests to validate Terraform code
2. **terraform-plan** - Creates execution plans on develop branch pushes
3. **terraform-apply** - Applies changes on main branch pushes
4. **terraform-destroy** - Manual destruction via workflow dispatch

## Setup Instructions

### 1. Configure Repository Secrets

Add the following secrets to your GitHub repository:

- `AWS_ACCESS_KEY_ID` - Your AWS access key ID
- `AWS_SECRET_ACCESS_KEY` - Your AWS secret access key

Go to: Repository Settings → Secrets and variables → Actions → New repository secret

### 2. Set Up Environments (Optional but Recommended)

Create a `production` environment in your repository for additional protection:

1. Go to Repository Settings → Environments
2. Create a new environment called `production`
3. Add protection rules (e.g., required reviewers, deployment branches)

### 3. Configure Terraform Backend (Recommended)

Add a backend configuration to your `main.tf` for state management:

```hcl
terraform {
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "sparkling-water/terraform.tfstate"
    region = "us-east-1"
  }
  # ...existing configuration...
}
```

## Workflow Triggers

### Automatic Triggers

- **Pull Requests to main**: Runs validation and planning
- **Push to develop**: Runs planning only
- **Push to main**: Runs planning and applies changes

### Manual Triggers

Use the "Actions" tab in GitHub and select "Terraform Deployment" to manually:
- Run a plan
- Apply changes
- Destroy infrastructure

## Workflow Behavior

### Pull Request Flow
1. Format check (`terraform fmt`)
2. Validation (`terraform validate`)
3. Planning (`terraform plan`)

### Develop Branch Flow
1. Creates and uploads a Terraform plan
2. Plan is stored as an artifact for 5 days

### Main Branch Flow
1. Downloads the plan from develop
2. Applies the plan automatically
3. Requires `production` environment approval (if configured)

## Security Features

- Uses specific Terraform version (1.6.0)
- Only triggers on changes to `infrastructure/terraform/**`
- Environment protection for production deployments
- Secrets are properly scoped to job steps

## Customization

You can modify the workflow by editing `.github/workflows/terraform.yml`:

- Change Terraform version in `TF_VERSION` environment variable
- Modify branch names in trigger conditions
- Add additional validation steps
- Configure different AWS regions