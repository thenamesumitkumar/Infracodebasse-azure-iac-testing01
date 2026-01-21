# Storage account for boot diagnostics and logs
resource "azurerm_storage_account" "diagnostics" {
  name                     = "${replace(local.name_prefix, "-", "")}diag${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier            = "Standard"
  account_replication_type = "LRS"
  account_kind            = "StorageV2"

  # Security settings
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  # Enable blob versioning and change feed
  blob_properties {
    versioning_enabled  = true
    change_feed_enabled = true

    # Configure soft delete
    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  # Network access rules
  network_rules {
    default_action             = "Deny"
    virtual_network_subnet_ids = [azurerm_subnet.main.id]
    ip_rules                   = [] # Add your IP addresses here for management access
    bypass                     = ["AzureServices"]
  }

  tags = local.common_tags
}

# Storage container for VM diagnostics
resource "azurerm_storage_container" "vm_diagnostics" {
  name                  = "vm-diagnostics"
  storage_account_name  = azurerm_storage_account.diagnostics.name
  container_access_type = "private"
}

# Storage container for logs
resource "azurerm_storage_container" "logs" {
  name                  = "logs"
  storage_account_name  = azurerm_storage_account.diagnostics.name
  container_access_type = "private"
}

# Data disks for the VM
resource "azurerm_managed_disk" "data" {
  count                = var.data_disk_count
  name                 = "${local.name_prefix}-vm-datadisk-${count.index + 1}"
  location             = azurerm_resource_group.main.location
  resource_group_name  = azurerm_resource_group.main.name
  storage_account_type = var.disk_storage_account_type
  create_option        = "Empty"
  disk_size_gb         = var.data_disk_size_gb

  # Enable disk encryption for production
  encryption_settings {
    enabled = false # Set to true and configure disk encryption for production
  }

  tags = local.common_tags
}