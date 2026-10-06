# The label printer's own things.
terraform {
  required_version = ">= 1.9"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.81.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id                 = "d7e160d6-57ad-484f-a11a-2d4a9d6b84ad"
  resource_provider_registrations = "none"
}

data "azurerm_resource_group" "labels" {
  name = "rg-halbreck-labels"
}

locals {
  tags = {
    owner       = "tom.okafor"
    cost-center = "5210"
  }
}

# Label files wait here for the printer.
resource "azurerm_storage_account" "labels" {
  name                            = "sthalbrecklabels"
  resource_group_name             = data.azurerm_resource_group.labels.name
  location                        = data.azurerm_resource_group.labels.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = local.tags
}

resource "azurerm_network_security_group" "labels" {
  name                = "nsg-halbreck-labels"
  resource_group_name = data.azurerm_resource_group.labels.name
  location            = data.azurerm_resource_group.labels.location
  tags                = local.tags

  security_rule {
    name                       = "allow-https"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = "10.38.0.0/16"
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_range     = "443"
  }
}
