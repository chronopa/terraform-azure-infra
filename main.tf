terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "tf-state"
    storage_account_name = "tfstate"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}

provider "kubernetes" {
  host                   = azurerm_kubernetes_cluster.aks.kube_config.0.host
  client_certificate    = base64decode(azurerm_kubernetes_cluster.aks.kube_config.0.client_certificate)
  client_key            = base64decode(azurerm_kubernetes_cluster.aks.kube_config.0.client_key)
  cluster_ca_certificate = base64decode(azurerm_kubernetes_cluster.aks.kube_config.0.cluster_ca_certificate)
}

# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "devops-${var.environment}-rg"
  location = var.azure_region
  tags     = var.common_tags
}

# Container Registry
resource "azurerm_container_registry" "acr" {
  name                = "devops${var.environment}acr"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = var.acr_sku
  admin_enabled       = true

  tags = var.common_tags
}

# AKS Cluster
resource "azurerm_kubernetes_cluster" "aks" {
  name                = "devops-${var.environment}-aks"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "devops-${var.environment}"
  kubernetes_version  = var.k8s_version

  default_node_pool {
    name            = "default"
    node_count      = var.node_count
    vm_size         = var.vm_size
    os_disk_size_gb = 30

    enable_auto_scaling = true
    min_count          = var.min_nodes
    max_count          = var.max_nodes
  }

  service_principal {
    client_id     = azurerm_service_principal.sp.client_id
    client_secret = azurerm_client_secret.sp_secret.value
  }

  network_profile {
    network_plugin = "azure"
    dns_service_ip = "10.0.0.10"
    service_cidr   = "10.0.0.0/16"
  }

  tags = var.common_tags
}

# Service Principal
resource "azurerm_service_principal" "sp" {
  application_id = azurerm_service_principal.sp.application_id
  display_name   = "devops-${var.environment}-sp"
}

resource "azurerm_client_secret" "sp_secret" {
  service_principal_id = azurerm_service_principal.sp.id
  value                = random_password.sp_secret.result
  end_date             = "2099-01-01T00:00:00Z"
}

resource "random_password" "sp_secret" {
  length  = 32
  special = true
}

# ACR Role Assignment
resource "azurerm_role_assignment" "aks_acr" {
  principal_id       = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  role_definition_name = "AcrPull"
  scope              = azurerm_container_registry.acr.id
}

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "law" {
  name                = "devops-${var.environment}-law"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.common_tags
}

output "kubernetes_cluster_name" {
  value       = azurerm_kubernetes_cluster.aks.name
  description = "AKS cluster name"
}

output "resource_group_name" {
  value       = azurerm_resource_group.rg.name
  description = "Resource group name"
}

output "acr_login_server" {
  value       = azurerm_container_registry.acr.login_server
  description = "Container registry login server"
}
