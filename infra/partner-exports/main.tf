# Where partners pick up their nightly exports. .github/workflows/partner-exports.yml deploys it.
terraform {
  required_version = ">= 1.9"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.81.0"
    }
  }
  backend "azurerm" {
    storage_account_name = "sthalbrecktfstate"
    container_name       = "partner-exports"
    key                  = "prod.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

resource "azurerm_resource_group" "exports" {
  name     = "rg-halbreck-partner-exports"
  location = "centralus"
  tags     = local.tags
}

locals {
  tags = {
    owner       = "elena.soto"
    cost-center = "5210"
  }
}
