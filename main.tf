#Resource Group for Source 
resource "azurerm_resource_group" "source" {
  name     = var.resource_group_name_Source
  location = var.location_source
}

#Resource Group for Target
resource "azurerm_resource_group" "target" {
  name     = var.resource_group_name_Target
  location = var.location_Target
}

#Virtual Machine
resource "azurerm_virtual_machine" "VM" {
  name                  = "VM"
  location              = var.location_source
  resource_group_name   = azurerm_resource_group.source.name
  vm_size               = "Standard_B1s"
  network_interface_ids = [azurerm_network_interface.nic.id]
  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts"
    version   = "latest"
  }
  storage_os_disk {
    name              = "vm-os-disk"
    os_type           = "Linux"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Premium_LRS"
  }

  os_profile {
    admin_username = "azureuser"
    admin_password = "Testbook@123"
    computer_name  = "VM"
  }

  os_profile_linux_config {
    disable_password_authentication = false
  }
}

#Recover service vault
resource "azurerm_recovery_services_vault" "RSV" {
  name                = "RSV"
  resource_group_name = azurerm_resource_group.target.name
  location            = var.location_Target
  sku                 = "Standard"
}

#Site Recover fabric Source
resource "azurerm_site_recovery_fabric" "source" {
  name                = "source-fabric"
  resource_group_name = azurerm_resource_group.target.name
  recovery_vault_name = azurerm_recovery_services_vault.RSV.name
  location            = azurerm_resource_group.source.location
}


#Site Recover fabric Target
resource "azurerm_site_recovery_fabric" "target" {
  name                = "Target-fabric"
  resource_group_name = azurerm_resource_group.target.name
  recovery_vault_name = azurerm_recovery_services_vault.RSV.name
  location            = azurerm_resource_group.target.location
}

#site recovery protection container Source
resource "azurerm_site_recovery_protection_container" "source" {
  name                 = "source-protection-container"
  resource_group_name  = azurerm_resource_group.target.name
  recovery_vault_name  = azurerm_recovery_services_vault.RSV.name
  recovery_fabric_name = azurerm_site_recovery_fabric.source.name
}

#site recovery protection container Target
resource "azurerm_site_recovery_protection_container" "target" {
  name                 = "target-protection-container"
  resource_group_name  = azurerm_resource_group.target.name
  recovery_vault_name  = azurerm_recovery_services_vault.RSV.name
  recovery_fabric_name = azurerm_site_recovery_fabric.target.name
}

#site recovery replication policy
resource "azurerm_site_recovery_replication_policy" "policy" {
  name                                                 = "policy"
  resource_group_name                                  = azurerm_resource_group.target.name
  recovery_vault_name                                  = azurerm_recovery_services_vault.RSV.name
  recovery_point_retention_in_minutes                  = 24 * 60
  application_consistent_snapshot_frequency_in_minutes = 4 * 60
}

#site recovery protection container mapping
resource "azurerm_site_recovery_protection_container_mapping" "container_mapping" {
  name                                      = "container-mapping"
  resource_group_name                       = azurerm_resource_group.target.name
  recovery_vault_name                       = azurerm_recovery_services_vault.RSV.name
  recovery_fabric_name                      = azurerm_site_recovery_fabric.source.name
  recovery_source_protection_container_name = azurerm_site_recovery_protection_container.source.name
  recovery_target_protection_container_id   = azurerm_site_recovery_protection_container.target.id
  recovery_replication_policy_id            = azurerm_site_recovery_replication_policy.policy.id

}

#site recovery network mapping
resource "azurerm_site_recovery_network_mapping" "network-mapping" {
  name                        = "network-mapping"
  resource_group_name         = azurerm_resource_group.target.name
  recovery_vault_name         = azurerm_recovery_services_vault.RSV.name
  source_recovery_fabric_name = azurerm_site_recovery_fabric.source.name
  target_recovery_fabric_name = azurerm_site_recovery_fabric.target.name
  source_network_id           = azurerm_virtual_network.source.id
  target_network_id           = azurerm_virtual_network.Target.id
}

#Storage Account
resource "azurerm_storage_account" "source" {
  name                     = "sourcerecoverycache"
  resource_group_name      = azurerm_resource_group.source.name
  location                 = azurerm_resource_group.source.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

#Virtual Network for Source
resource "azurerm_virtual_network" "source" {
  name                = "Vnet-Source"
  resource_group_name = azurerm_resource_group.source.name
  address_space       = ["192.168.1.0/26"]
  location            = azurerm_resource_group.source.location
}

#Virtual Network for Target
resource "azurerm_virtual_network" "Target" {
  name                = "Vnet-Target"
  resource_group_name = azurerm_resource_group.target.name
  address_space       = ["192.168.2.0/26"]
  location            = azurerm_resource_group.target.location
}

#Subnet for Source Network 

resource "azurerm_subnet" "source" {
  name                 = "Source-Subnet"
  resource_group_name  = azurerm_resource_group.source.name
  virtual_network_name = azurerm_virtual_network.source.name
  address_prefixes     = ["192.168.1.0/26"]
}

#Subnet for Target Network 
resource "azurerm_subnet" "target" {
  name                 = "Target-Subnet"
  resource_group_name  = azurerm_resource_group.target.name
  virtual_network_name = azurerm_virtual_network.Target.name
  address_prefixes     = ["192.168.2.0/26"]
}

#Public Ip for Source 
resource "azurerm_public_ip" "source" {
  name                = "vm-public-ip-source"
  allocation_method   = "Static"
  location            = azurerm_resource_group.source.location
  resource_group_name = azurerm_resource_group.source.name
  sku                 = "Basic"
}

#Public Ip for  Target 
resource "azurerm_public_ip" "target" {
  name                = "vm-public-ip-target"
  allocation_method   = "Static"
  location            = azurerm_resource_group.target.location
  resource_group_name = azurerm_resource_group.target.name
  sku                 = "Basic"
}

# NIC for VM 
resource "azurerm_network_interface" "nic" {
  name                = "vm-NIC"
  resource_group_name = azurerm_resource_group.source.name
  location            = azurerm_resource_group.source.location
  ip_configuration {
    name                          = "nic"
    subnet_id                     = azurerm_subnet.source.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.source.id

  }
}

#Site recovery replicated Virtual Machine
resource "azurerm_site_recovery_replicated_vm" "vm_replicated" {
  name                                      = "VM-Replicated "
  resource_group_name                       = azurerm_resource_group.target.name
  recovery_vault_name                       = azurerm_recovery_services_vault.RSV.name
  source_recovery_fabric_name               = azurerm_site_recovery_fabric.source.name
  source_vm_id                              = azurerm_virtual_machine.VM.id
  recovery_replication_policy_id            = azurerm_site_recovery_replication_policy.policy.id
  source_recovery_protection_container_name = azurerm_site_recovery_protection_container.source.name
  target_resource_group_id                  = azurerm_resource_group.target.id
  target_recovery_fabric_id                 = azurerm_site_recovery_fabric.target.id
  target_recovery_protection_container_id   = azurerm_site_recovery_protection_container.target.id

  managed_disk {
    disk_id                    = azurerm_virtual_machine.VM.storage_os_disk[0].managed_disk_id
    staging_storage_account_id = azurerm_storage_account.source.id
    target_resource_group_id   = azurerm_resource_group.target.id
    target_disk_type           = "Premium_LRS"
    target_replica_disk_type   = "Premium_LRS"
  }

  network_interface {
    source_network_interface_id   = azurerm_network_interface.nic.id
    target_subnet_name            = azurerm_subnet.target.name
    recovery_public_ip_address_id = azurerm_public_ip.target.id
  }
  depends_on = [azurerm_site_recovery_protection_container_mapping.container_mapping, azurerm_site_recovery_network_mapping.network-mapping]

}
