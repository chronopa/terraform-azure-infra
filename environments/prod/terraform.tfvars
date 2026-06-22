environment  = "prod"
azure_region = "westeurope"
node_count   = 3
min_nodes    = 2
max_nodes    = 10
vm_size      = "Standard_B2s"
k8s_version  = "1.27"
acr_sku      = "Standard"

common_tags = {
  project     = "devops-app"
  environment = "production"
  managed_by  = "terraform"
  cost_center = "engineering"
}
