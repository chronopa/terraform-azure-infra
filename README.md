# Terraform Azure Infrastructure as Code

Infrastructure as Code for deploying a complete DevOps environment on Microsoft Azure using Terraform.

## Architecture

```
┌──────────────────────────────────────────────────┐
│             Azure Resource Group                  │
├──────────────────────────────────────────────────┤
│                                                   │
│  ┌─────────────────────────────────────────────┐ │
│  │  Azure Kubernetes Service (AKS)             │ │
│  │  ├─ Node Pool 1 (Standard_B2s)              │ │
│  │  ├─ Node Pool 2 (Standard_B2s)              │ │
│  │  └─ Networking (Azure CNI)                  │ │
│  └──────────────┬──────────────────────────────┘ │
│                 │                                 │
│  ┌──────────────┴──────────────────────────────┐ │
│  │  Azure Container Registry (ACR)             │ │
│  │  └─ Docker image repository                 │ │
│  └─────────────────────────────────────────────┘ │
│                                                   │
│  ┌─────────────────────────────────────────────┐ │
│  │  Log Analytics Workspace                    │ │
│  │  └─ Monitoring & Diagnostics                │ │
│  └─────────────────────────────────────────────┘ │
│                                                   │
└──────────────────────────────────────────────────┘
```

## Prerequisites

- Terraform >= 1.0
- Azure CLI installed and authenticated
- Azure subscription

## Directory Structure

```
├── main.tf                      # Primary resources
├── variables.tf                 # Variable definitions
├── environments/
│   ├── prod/
│   │   └── terraform.tfvars    # Production values
│   └── staging/
│       └── terraform.tfvars    # Staging values
└── README.md
```

## Setup

### 1. Initialize Azure Storage for Remote State

```bash
# Create resource group
az group create --name tf-state --location westeurope

# Create storage account
az storage account create \
  --resource-group tf-state \
  --name tfstate \
  --sku Standard_LRS \
  --encryption-services blob

# Create blob container
az storage container create --name tfstate \
  --account-name tfstate
```

### 2. Initialize Terraform

```bash
# Login to Azure
az login

# Initialize Terraform (configure backend)
terraform init

# Validate configuration
terraform validate
```

### 3. Plan & Apply

```bash
# Plan deployment
terraform plan -var-file="environments/prod/terraform.tfvars" -out=tfplan

# Apply configuration
terraform apply tfplan

# Get outputs
terraform output
```

## Environment Separation

### Production
```bash
terraform plan -var-file="environments/prod/terraform.tfvars"
terraform apply -var-file="environments/prod/terraform.tfvars"
```

### Staging
```bash
terraform plan -var-file="environments/staging/terraform.tfvars"
terraform apply -var-file="environments/staging/terraform.tfvars"
```

## Key Resources Created

- **Azure Resource Group**: Logical container for resources
- **AKS Cluster**: Kubernetes cluster with auto-scaling
- **Azure Container Registry**: Private Docker registry
- **Service Principal**: Authentication for AKS
- **Log Analytics**: Monitoring and diagnostics
- **Virtual Network**: Network infrastructure

## Accessing the Cluster

```bash
# Get kubeconfig
az aks get-credentials \
  --resource-group devops-prod-rg \
  --name devops-prod-aks \
  --admin

# Verify access
kubectl cluster-info
kubectl get nodes
```

## Scaling

Update node count in terraform.tfvars:

```hcl
min_nodes = 2
max_nodes = 10
```

Then apply:
```bash
terraform plan
terraform apply
```

## Destroying Resources

```bash
# Plan destruction
terraform plan -destroy

# Destroy all resources
terraform destroy
```

## Cost Optimization

- Use `Standard_B1s` or `Standard_B2s` for non-production
- Set appropriate `max_nodes` to prevent overspending
- Monitor usage in Azure Cost Management

## Monitoring

```bash
# View resource groups
az group list

# View AKS clusters
az aks list

# View container registry
az acr list

# Check resource usage
az monitor metrics list --resource /subscriptions/{id}/...
```

## Troubleshooting

**Terraform state lock:**
```bash
terraform force-unlock <lock-id>
```

**AKS connectivity issues:**
```bash
az aks show --resource-group devops-prod-rg --name devops-prod-aks
```

**ACR authentication:**
```bash
az acr login --name devopsacr
```

## Best Practices Implemented

- ✅ Remote state management
- ✅ Environment separation
- ✅ Variable validation
- ✅ Resource tagging
- ✅ Auto-scaling configuration
- ✅ Security principal management
- ✅ Monitoring setup

## License
MIT
