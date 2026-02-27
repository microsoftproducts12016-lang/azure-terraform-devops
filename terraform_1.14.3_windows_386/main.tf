provider "azurerm" {
  features {}
}

variable "prefix" {
  default = "test"
}

resource "azurerm_resource_group" "rg" {
  name     = "${var.prefix}-rg"
  location = "East US"
}

resource "azurerm_virtual_network" "vnet" {
  name = "test-Vnet"
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  address_space = ["10.10.0.0/16"]
}

resource "azurerm_subnet" "snet" {
  name = "test-Snet"
  resource_group_name = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes = ["10.10.1.0/24"]  
}

resource "azurerm_public_ip" "pip" {
  name = "pip-win-2019"
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  allocation_method = "Static"
  sku = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name = "test-nic"
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location

  ip_configuration {
    name = "internal"
    subnet_id = azurerm_subnet.snet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.pip.id
  }
}

resource "azurerm_virtual_machine" "vm" {
  name = "win-2019"
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  vm_size = "Standard_DC1ds_v3"

  network_interface_ids = [
    azurerm_network_interface.nic.id
  ]

  storage_os_disk {
    name              = "win2019osdisk"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }

  storage_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-datacenter-gensecond"
    version   = "17763.7558.250705"
  }

  # az vm image list --publisher MicrosoftWindowsServer --offer WindowsServer --sku 2019-Datacenter --all -o table


  os_profile {
    computer_name  = "azureuser"
    admin_username = "azureuser"
    admin_password = "Password@123"
  }

  os_profile_windows_config {
    enable_automatic_upgrades = true
    provision_vm_agent = true
  }

}