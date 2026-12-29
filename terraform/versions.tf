# Reference Starter Terraform — translated from the documented 3-tier Azure landing zone design.
# Configure an encrypted remote backend (e.g., azurerm Storage Account + locking) before team/prod use.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}
