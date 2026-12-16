variable "stack_hci_logical_networks" {
  description = <<EOT
Map of stack_hci_logical_networks, attributes below
Required:
    - custom_location_id
    - location
    - name
    - resource_group_name
    - virtual_switch_name
    - subnet (block):
        - address_prefix (optional)
        - ip_allocation_method (required)
        - ip_pool (optional, block):
            - end (required)
            - start (required)
        - route (optional, block):
            - address_prefix (required)
            - name (optional)
            - next_hop_ip_address (required)
        - vlan_id (optional)
Optional:
    - dns_servers
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    custom_location_id  = string
    location            = string
    name                = string
    resource_group_name = string
    virtual_switch_name = string
    dns_servers         = optional(list(string))
    tags                = optional(map(string))
    subnet = object({
      address_prefix       = optional(string)
      ip_allocation_method = string
      ip_pool = optional(list(object({
        end   = string
        start = string
      })))
      route = optional(object({
        address_prefix      = string
        name                = optional(string)
        next_hop_ip_address = string
      }))
      vlan_id = optional(number)
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        can(regex("^[a-zA-Z0-9][\\-\\.\\_a-zA-Z0-9]{0,62}[a-zA-Z0-9]$", v.name))
      )
    ])
    error_message = "name must begin and end with an alphanumeric character, be between 2 and 64 characters in length and can only contain alphanumeric characters, hyphens, periods or underscores."
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        can(regex("^(/[^/]+/[^/]+)+$", v.custom_location_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        length(v.virtual_switch_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        contains(["Dynamic", "Static"], v.subnet.ip_allocation_method)
      )
    ])
    error_message = "must be one of: \"Dynamic\", \"Static\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        v.subnet.route == null || (v.subnet.route.name == null || (can(regex("^[a-zA-Z0-9][\\-\\.\\_a-zA-Z0-9]{0,78}[a-zA-Z0-9]$", v.subnet.route.name))))
      )
    ])
    error_message = "name must be between 2 and 80 characters and can only contain alphanumberic characters, hyphen, dot and underline"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        v.subnet.vlan_id == null || (v.subnet.vlan_id >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_logical_networks : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 9 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

