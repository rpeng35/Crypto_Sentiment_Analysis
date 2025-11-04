# Subnets Module

This Terraform module retrieves subnet information from AWS based on various filtering criteria.

## Features

- Retrieves subnets from a specified VPC or the default VPC
- Filters subnets by availability zones
- Filters subnets by tags (including subnet type)
- Separates public and private subnets
- Provides detailed subnet information

## Usage

### Basic Usage (Get all subnets from default VPC)

```hcl
module "subnets" {
  source = "./modules/subnets"
}
```

### Get subnets from a specific VPC

```hcl
module "subnets" {
  source = "./modules/subnets"
  vpc_id = "vpc-12345678"
}
```

### Filter by availability zones

```hcl
module "subnets" {
  source = "./modules/subnets"
  vpc_id = "vpc-12345678"
  availability_zones = ["us-east-1a", "us-east-1b"]
}
```

### Filter by subnet type

```hcl
module "subnets" {
  source = "./modules/subnets"
  vpc_id = "vpc-12345678"
  subnet_type = "private"
}
```

### Filter by custom tags

```hcl
module "subnets" {
  source = "./modules/subnets"
  vpc_id = "vpc-12345678"
  subnet_tags = {
    Environment = "production"
    Project     = "myapp"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vpc_id | VPC ID to get subnets from. If not provided, the default VPC will be used. | `string` | `null` | no |
| availability_zones | List of availability zones to filter subnets by | `list(string)` | `null` | no |
| subnet_type | Type of subnets to filter by (e.g., 'public', 'private'). Expects a 'Type' tag on subnets. | `string` | `null` | no |
| subnet_tags | Map of tags to filter subnets by | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| subnet_ids | List of subnet IDs |
| subnet_details | Map of subnet details with subnet ID as key |
| public_subnet_ids | List of public subnet IDs (subnets that map public IPs on launch) |
| private_subnet_ids | List of private subnet IDs (subnets that don't map public IPs on launch) |
| vpc_id | VPC ID of the retrieved subnets |
| availability_zones | List of availability zones for the retrieved subnets |

## Examples

### Using the outputs

```hcl
module "subnets" {
  source = "./modules/subnets"
  vpc_id = "vpc-12345678"
}

# Use subnet IDs in other resources
resource "aws_instance" "example" {
  count           = length(module.subnets.public_subnet_ids)
  subnet_id       = module.subnets.public_subnet_ids[count.index]
  # ... other configuration
}

# Access detailed subnet information
output "subnet_details" {
  value = module.subnets.subnet_details
}
```