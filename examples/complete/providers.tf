terraform {
  required_version = ">= 1.6.0"

  required_providers {
    pingone = {
      source  = "pingidentity/pingone"
      version = ">= 1.0.0, < 2.0.0"
    }
  }
}

provider "pingone" {
  client_id      = var.pingone_worker_client_id
  client_secret  = var.pingone_worker_client_secret
  environment_id = var.pingone_worker_environment_id
  region_code    = var.pingone_region_code
}
