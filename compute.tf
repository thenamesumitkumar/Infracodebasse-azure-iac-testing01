# Network Interface for the VM
resource "azurerm_network_interface" "main" {
  name                = "${local.name_prefix}-vm-nic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
  }
}

# Virtual Machine
resource "azurerm_linux_virtual_machine" "main" {
  count               = var.vm_os_type == "Linux" ? 1 : 0
  name                = "${local.name_prefix}-vm"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = local.common_tags

  # Disable password authentication for Linux VMs (use SSH keys)
  disable_password_authentication = var.admin_password == "" ? true : false

  network_interface_ids = [
    azurerm_network_interface.main.id,
  ]

  # SSH key configuration for Linux VMs
  dynamic "admin_ssh_key" {
    for_each = var.admin_password == "" && var.vm_os_type == "Linux" ? [1] : []
    content {
      username   = var.admin_username
      public_key = file(var.ssh_public_key_path)
    }
  }

  # OS disk configuration
  os_disk {
    name                 = "${local.name_prefix}-vm-osdisk"
    caching              = "ReadWrite"
    storage_account_type = var.disk_storage_account_type
    disk_size_gb         = var.os_disk_size_gb
  }

  # Ubuntu 22.04 LTS image
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # Boot diagnostics
  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.diagnostics.primary_blob_endpoint
  }

  # VM identity for Azure services access
  identity {
    type = "SystemAssigned"
  }
}

# Windows Virtual Machine (alternative to Linux)
resource "azurerm_windows_virtual_machine" "main" {
  count               = var.vm_os_type == "Windows" ? 1 : 0
  name                = "${local.name_prefix}-vm"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password != "" ? var.admin_password : "P@ssw0rd123!"
  tags                = local.common_tags

  network_interface_ids = [
    azurerm_network_interface.main.id,
  ]

  # OS disk configuration
  os_disk {
    name                 = "${local.name_prefix}-vm-osdisk"
    caching              = "ReadWrite"
    storage_account_type = var.disk_storage_account_type
    disk_size_gb         = var.os_disk_size_gb
  }

  # Windows Server 2022 Datacenter image
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-g2"
    version   = "latest"
  }

  # Boot diagnostics
  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.diagnostics.primary_blob_endpoint
  }

  # VM identity for Azure services access
  identity {
    type = "SystemAssigned"
  }
}

# Attach data disks to the VM
resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  count              = var.data_disk_count
  managed_disk_id    = azurerm_managed_disk.data[count.index].id
  virtual_machine_id = var.vm_os_type == "Linux" ? azurerm_linux_virtual_machine.main[0].id : azurerm_windows_virtual_machine.main[0].id
  lun                = count.index
  caching            = "ReadWrite"
}

# VM Extension for Linux - Azure Monitor Agent
resource "azurerm_virtual_machine_extension" "monitor_agent_linux" {
  count                      = var.vm_os_type == "Linux" ? 1 : 0
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.main[0].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.21"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true

  tags = local.common_tags
}

# VM Extension for Windows - Azure Monitor Agent
resource "azurerm_virtual_machine_extension" "monitor_agent_windows" {
  count                      = var.vm_os_type == "Windows" ? 1 : 0
  name                       = "AzureMonitorWindowsAgent"
  virtual_machine_id         = azurerm_windows_virtual_machine.main[0].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.14"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true

  tags = local.common_tags
}

# VM Extension for Linux - Dependency Agent
resource "azurerm_virtual_machine_extension" "dependency_agent_linux" {
  count                      = var.vm_os_type == "Linux" ? 1 : 0
  name                       = "DependencyAgentLinux"
  virtual_machine_id         = azurerm_linux_virtual_machine.main[0].id
  publisher                  = "Microsoft.Azure.Monitoring.DependencyAgent"
  type                       = "DependencyAgentLinux"
  type_handler_version       = "9.10"
  auto_upgrade_minor_version = true

  tags = local.common_tags
}

# VM Extension for Windows - Dependency Agent
resource "azurerm_virtual_machine_extension" "dependency_agent_windows" {
  count                      = var.vm_os_type == "Windows" ? 1 : 0
  name                       = "DependencyAgentWindows"
  virtual_machine_id         = azurerm_windows_virtual_machine.main[0].id
  publisher                  = "Microsoft.Azure.Monitoring.DependencyAgent"
  type                       = "DependencyAgentWindows"
  type_handler_version       = "9.10"
  auto_upgrade_minor_version = true

  tags = local.common_tags
}