variable "environment" {
  type        = string
  description = "Environment name (prod, staging, dev)"
  validation {
    condition     = contains(["prod", "staging", "dev"], var.environment)
    error_message = "Environment must be prod, staging, or dev."
  }
}

variable "azure_region" {
  type        = string
  description = "Azure region"
  default     = "westeurope"
}

variable "node_count" {
  type        = number
  description = "Initial number of nodes"
  default     = 2
}

variable "min_nodes" {
  type        = number
  description = "Minimum number of nodes"
  default     = 1
}

variable "max_nodes" {
  type        = number
  description = "Maximum number of nodes"
  default     = 5
}

variable "vm_size" {
  type        = string
  description = "VM size for nodes"
  default     = "Standard_B2s"
}

variable "k8s_version" {
  type        = string
  description = "Kubernetes version"
  default     = "1.27"
}

variable "acr_sku" {
  type        = string
  description = "ACR SKU"
  default     = "Standard"
}

variable "common_tags" {
  type = map(string)
  default = {
    project     = "devops-app"
    managed_by  = "terraform"
    environment = "production"
  }
}
