variable "dev_test_windows_virtual_machines" {
  description = <<EOT
Map of dev_test_windows_virtual_machines, attributes below
Required:
    - lab_name
    - lab_subnet_name
    - lab_virtual_network_id
    - location
    - name
    - password (or both of the two fields below)
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
    - resource_group_name
    - size
    - storage_type
    - username
    - gallery_image_reference (block):
        - offer (required)
        - publisher (required)
        - sku (required)
        - version (required)
Optional:
    - allow_claim
    - disallow_public_ip_address
    - notes
    - tags
    - inbound_nat_rule (block):
        - backend_port (required)
        - protocol (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    lab_name                       = string
    lab_subnet_name                = string
    lab_virtual_network_id         = string
    location                       = string
    name                           = string
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    resource_group_name            = string
    size                           = string
    storage_type                   = string
    username                       = string
    allow_claim                    = optional(bool)
    disallow_public_ip_address     = optional(bool)
    notes                          = optional(string)
    tags                           = optional(map(string))
    gallery_image_reference = object({
      offer     = string
      publisher = string
      sku       = string
      version   = string
    })
    inbound_nat_rule = optional(list(object({
      backend_port = number
      protocol     = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        v.password != null || (v.password_key_vault_id != null && v.password_key_vault_secret_name != null)
      )
    ])
    error_message = "must set password, or both password_key_vault_id and password_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        (can(regex("^([a-zA-Z0-9]{1})([a-zA-Z0-9-]+)([a-zA-Z0-9]{1})$", v.name))) && (can(regex("([a-zA-Z-]+)", v.name)))
      )
    ])
    error_message = "all of: may contain letters, numbers, or '-', must begin and end with a letter or number; cannot be all numbers (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        can(regex("^[A-Za-z0-9_-]+$", v.lab_name))
      )
    ])
    error_message = "Lab Name can only include alphanumeric characters, underscores, hyphens."
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        contains(["Standard", "Premium"], v.storage_type)
      )
    ])
    error_message = "must be one of: \"Standard\", \"Premium\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        v.inbound_nat_rule == null || alltrue([for item in v.inbound_nat_rule : (contains(["Tcp", "Udp"], item.protocol))])
      )
    ])
    error_message = "must be one of: \"Tcp\", \"Udp\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        v.inbound_nat_rule == null || alltrue([for item in v.inbound_nat_rule : (item.backend_port >= 1 && item.backend_port <= 65535)])
      )
    ])
    error_message = "must be a valid port number (1-65535)"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_test_windows_virtual_machines : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

