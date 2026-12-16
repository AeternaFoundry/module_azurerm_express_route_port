variable "express_route_ports" {
  description = <<EOT
Map of express_route_ports, attributes below
Required:
    - bandwidth_in_gbps
    - encapsulation
    - location
    - name
    - peering_location
    - resource_group_name
Optional:
    - billing_type
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - link1 (block):
        - admin_enabled (optional)
        - macsec_cak_keyvault_secret_id (optional)
        - macsec_cipher (optional)
        - macsec_ckn_keyvault_secret_id (optional)
        - macsec_sci_enabled (optional)
    - link2 (block):
        - admin_enabled (optional)
        - macsec_cak_keyvault_secret_id (optional)
        - macsec_cipher (optional)
        - macsec_ckn_keyvault_secret_id (optional)
        - macsec_sci_enabled (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    bandwidth_in_gbps   = number
    encapsulation       = string
    location            = string
    name                = string
    peering_location    = string
    resource_group_name = string
    billing_type        = optional(string)
    tags                = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    link1 = optional(object({
      admin_enabled                 = optional(bool)
      macsec_cak_keyvault_secret_id = optional(string)
      macsec_cipher                 = optional(string)
      macsec_ckn_keyvault_secret_id = optional(string)
      macsec_sci_enabled            = optional(bool)
    }))
    link2 = optional(object({
      admin_enabled                 = optional(bool)
      macsec_cak_keyvault_secret_id = optional(string)
      macsec_cipher                 = optional(string)
      macsec_ckn_keyvault_secret_id = optional(string)
      macsec_sci_enabled            = optional(bool)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        can(regex("^[^\\W_]([\\w-.]{0,78}[\\w])?$", v.name))
      )
    ])
    error_message = "must match ^[^\\W_]([\\w-.]{0,78}[\\w])?$"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        length(v.peering_location) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        v.bandwidth_in_gbps >= 1
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        contains(["Dot1Q", "QinQ"], v.encapsulation)
      )
    ])
    error_message = "must be one of: \"Dot1Q\", \"QinQ\""
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        v.billing_type == null || (contains(["MeteredData", "UnlimitedData"], v.billing_type))
      )
    ])
    error_message = "must be one of: \"MeteredData\", \"UnlimitedData\""
  }
  validation {
    condition = alltrue([
      for k, v in var.express_route_ports : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

