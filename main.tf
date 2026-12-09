data "azurerm_key_vault_secret" "password" {
  for_each     = { for k, v in var.dev_test_windows_virtual_machines : k => v if v.password_key_vault_id != null && v.password_key_vault_secret_name != null }
  name         = each.value.password_key_vault_secret_name
  key_vault_id = each.value.password_key_vault_id
}
resource "azurerm_dev_test_windows_virtual_machine" "dev_test_windows_virtual_machines" {
  for_each = var.dev_test_windows_virtual_machines

  lab_name                   = each.value.lab_name
  lab_subnet_name            = each.value.lab_subnet_name
  lab_virtual_network_id     = each.value.lab_virtual_network_id
  location                   = each.value.location
  name                       = each.value.name
  password                   = each.value.password != null ? each.value.password : try(data.azurerm_key_vault_secret.password[each.key].value, null)
  resource_group_name        = each.value.resource_group_name
  size                       = each.value.size
  storage_type               = each.value.storage_type
  username                   = each.value.username
  allow_claim                = each.value.allow_claim
  disallow_public_ip_address = each.value.disallow_public_ip_address
  notes                      = each.value.notes
  tags                       = each.value.tags

  gallery_image_reference {
    offer     = each.value.gallery_image_reference.offer
    publisher = each.value.gallery_image_reference.publisher
    sku       = each.value.gallery_image_reference.sku
    version   = each.value.gallery_image_reference.version
  }

  dynamic "inbound_nat_rule" {
    for_each = each.value.inbound_nat_rule != null ? each.value.inbound_nat_rule : []
    content {
      backend_port = inbound_nat_rule.value.backend_port
      protocol     = inbound_nat_rule.value.protocol
    }
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

