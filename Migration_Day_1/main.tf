terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~3.0.0"
    }
  }
}
provider "azurerm" {
  features {}
  subscription_id = "e34397b2-486a-417d-bd5a-b9113a4a1b0c"
}
variable "location" {
  type    = string
  default = "East US"
}
variable "spoke_vnet_cidr" {
  type    = list(string)
  default = ["10.1.0.0/16", "10.2.0.0/16"]
}


resource "azurerm_resource_group" "hub-rg" {
  name     = "hub-rg"
  location = var.location
}
resource "azurerm_virtual_network" "hub_net" {
  name                = "hub-net"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.hub-rg.name
  subnet {
    name             = "AzureFirewallSubnet"
    address_prefixes = ["10.0.1.0/24"]
  }
  subnet {
    name             = "AzureBastionSubnet"
    address_prefixes = ["10.0.2.0/24"]
  }
  tags = {
    name = "saiabhiram"
  }
}
resource "azurerm_virtual_network" "spoke1_vnet" {
  name                = "spoke-vnet-1"
  resource_group_name = azurerm_resource_group.hub-rg.name
  location            = azurerm_resource_group.hub-rg.location
  address_space       = ["10.1.0.0/16"]
  subnet {
    name             = "vm-subnet-spoke-1"
    address_prefixes = ["10.1.0.0/24"]
  }
}
resource "azurerm_virtual_network" "spoke2_vnet" {
  name                = "spoke-vnet-2"
  address_space       = ["10.2.0.0/16"]
  location            = azurerm_resource_group.hub-rg.location
  resource_group_name = azurerm_resource_group.hub-rg.name
  subnet {
    name             = "vm-subnet-spoke-2"
    address_prefixes = ["10.2.0.0/24"]
  }
}

resource "azurerm_virtual_network_peering" "hub_to_spoke1" {
  name                         = "hub-to-spoke1"
  resource_group_name          = azurerm_resource_group.hub-rg.name
  virtual_network_name         = azurerm_virtual_network.hub_net.name
  remote_virtual_network_id    = azurerm_virtual_network.spoke1_vnet.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
}
resource "azurerm_virtual_network_peering" "spoke1_to_hub" {
  name                         = "spoke1-to-hub"
  resource_group_name          = azurerm_resource_group.hub-rg.name
  virtual_network_name         = azurerm_virtual_network.spoke1_vnet.name
  remote_virtual_network_id    = azurerm_virtual_network.hub_net.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  use_remote_gateways          = true
}
resource "azurerm_virtual_network_peering" "hub_to_spoke2" {
  name                         = "hub-to-spoke2"
  resource_group_name          = azurerm_resource_group.hub-rg.name
  virtual_network_name         = azurerm_virtual_network.hub_net.name
  remote_virtual_network_id    = azurerm_virtual_network.spoke2_vnet.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
}
resource "azurerm_virtual_network_peering" "spoke2_to_hub" {
  name                         = "spoke2-to-hub"
  resource_group_name          = azurerm_resource_group.hub-rg.name
  virtual_network_name         = azurerm_virtual_network.spoke2_vnet.name
  remote_virtual_network_id    = azurerm_virtual_network.hub_net.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  use_remote_gateways          = true
}

resource "azurerm_public_ip" "fw_pip" {
  name                = "fw-pip"
  resource_group_name = azurerm_resource_group.hub-rg.name
  location            = azurerm_resource_group.hub-rg.location
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_firewall" "hub_firewall" {
  name                = "hub-firewall"
  resource_group_name = azurerm_resource_group.hub-rg.name
  location            = azurerm_resource_group.hub-rg.location
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = "${azurerm_virtual_network.hub_net.id}/subnets/AzureFirewallSubnet"
    public_ip_address_id = azurerm_public_ip.fw_pip.id
  }
}
resource "azurerm_firewall_network_rule_collection" "allow_vm1_to_vm2" {
  name                = "allow-vm1-to-vm2"
  azure_firewall_name = azurerm_firewall.hub_firewall.name
  resource_group_name = azurerm_resource_group.hub-rg.name
  priority            = 100
  action              = "Allow"

  rule {
    name                  = "allow-vm1-to-vm2"
    source_addresses      = ["10.1.1.0/24"]
    destination_addresses = ["10.2.1.0/24"]
    destination_ports     = ["*"]
    protocols             = ["Any"]
  }
}
resource "azurerm_public_ip" "bastion_pip" {
  name                = "bastion-pip"
  resource_group_name = azurerm_resource_group.hub-rg.name
  location            = azurerm_resource_group.hub-rg.location
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_bastion_host" "hub_bastion" {
  name                = "hub-bastion"
  resource_group_name = azurerm_resource_group.hub-rg.name
  location            = azurerm_resource_group.hub-rg.location

  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = "${azurerm_virtual_network.hub_net.id}/subnets/AzureBastionSubnet"
    public_ip_address_id = azurerm_public_ip.bastion_pip.id
  }
}
