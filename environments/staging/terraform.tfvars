environment  = "staging"
azure_region = "westeurope"
node_count   = 1
min_nodes    = 1
max_nodes    = 3
vm_size      = "Standard_B1s"
k8s_version  = "1.27"
acr_sku      = "Basic"

common_tags = {
  project     = "devops-app"
  environment = "staging"
  managed_by  = "terraform"
  cost_center = "engineering"
}
