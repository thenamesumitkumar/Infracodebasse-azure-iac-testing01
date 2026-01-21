# Resource Group
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.main.location
}

# Networking
output "virtual_network_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "virtual_network_address_space" {
  description = "Address space of the virtual network"
  value       = azurerm_virtual_network.main.address_space
}

output "main_subnet_name" {
  description = "Name of the main subnet"
  value       = azurerm_subnet.main.name
}

output "bastion_subnet_name" {
  description = "Name of the Bastion subnet"
  value       = azurerm_subnet.bastion.name
}

# NAT Gateway
output "nat_gateway_name" {
  description = "Name of the NAT Gateway"
  value       = azurerm_nat_gateway.main.name
}

output "nat_gateway_public_ip" {
  description = "Public IP address of the NAT Gateway"
  value       = azurerm_public_ip.nat_gateway.ip_address
}

# Azure Bastion
output "bastion_host_name" {
  description = "Name of the Azure Bastion host"
  value       = azurerm_bastion_host.main.name
}

output "bastion_public_ip" {
  description = "Public IP address of the Azure Bastion"
  value       = azurerm_public_ip.bastion.ip_address
}

output "bastion_fqdn" {
  description = "FQDN of the Azure Bastion"
  value       = azurerm_public_ip.bastion.fqdn
}

# Virtual Machine
output "vm_name" {
  description = "Name of the virtual machine"
  value       = var.vm_os_type == "Linux" ? azurerm_linux_virtual_machine.main[0].name : azurerm_windows_virtual_machine.main[0].name
}

output "vm_private_ip" {
  description = "Private IP address of the virtual machine"
  value       = azurerm_network_interface.main.private_ip_address
}

output "vm_size" {
  description = "Size of the virtual machine"
  value       = var.vm_os_type == "Linux" ? azurerm_linux_virtual_machine.main[0].size : azurerm_windows_virtual_machine.main[0].size
}

output "vm_admin_username" {
  description = "Admin username for the virtual machine"
  value       = var.admin_username
}

output "vm_identity_principal_id" {
  description = "Principal ID of the VM's system-assigned managed identity"
  value       = var.vm_os_type == "Linux" ? azurerm_linux_virtual_machine.main[0].identity[0].principal_id : azurerm_windows_virtual_machine.main[0].identity[0].principal_id
}

# Storage
output "storage_account_name" {
  description = "Name of the diagnostics storage account"
  value       = azurerm_storage_account.diagnostics.name
}

output "storage_account_primary_endpoint" {
  description = "Primary blob endpoint of the storage account"
  value       = azurerm_storage_account.diagnostics.primary_blob_endpoint
}

output "data_disk_names" {
  description = "Names of the data disks"
  value       = azurerm_managed_disk.data[*].name
}

# Monitoring
output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.name
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.workspace_id
}

output "application_insights_name" {
  description = "Name of the Application Insights instance"
  value       = azurerm_application_insights.main.name
}

output "application_insights_instrumentation_key" {
  description = "Instrumentation key for Application Insights"
  value       = azurerm_application_insights.main.instrumentation_key
  sensitive   = true
}

output "application_insights_connection_string" {
  description = "Connection string for Application Insights"
  value       = azurerm_application_insights.main.connection_string
  sensitive   = true
}

# Security
output "network_security_group_name" {
  description = "Name of the main network security group"
  value       = azurerm_network_security_group.main.name
}

output "bastion_network_security_group_name" {
  description = "Name of the Bastion network security group"
  value       = azurerm_network_security_group.bastion.name
}

# Connection Information
output "connection_instructions" {
  description = "Instructions for connecting to the VM"
  value = <<-EOT
    To connect to your VM:

    1. Navigate to the Azure Portal
    2. Go to your VM: ${var.vm_os_type == "Linux" ? azurerm_linux_virtual_machine.main[0].name : azurerm_windows_virtual_machine.main[0].name}
    3. Click on "Bastion" in the left menu
    4. Use these credentials:
       - Username: ${var.admin_username}
       ${var.vm_os_type == "Windows" ? "- Password: [Use the password you provided]" : "- Authentication: SSH key (password disabled for security)"}

    Bastion URL: https://portal.azure.com/#@/resource${azurerm_bastion_host.main.id}

    Note: The VM has no direct internet access for security. All connections must go through Azure Bastion.
  EOT
}