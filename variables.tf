variable "api_management_standalone_gateways" {
  description = <<EOT
Map of api_management_standalone_gateways, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku (block):
        - capacity (optional)
        - name (required)
Optional:
    - backend_subnet_id
    - tags
    - virtual_network_type
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location             = string
    name                 = string
    resource_group_name  = string
    backend_subnet_id    = optional(string)
    tags                 = optional(map(string))
    virtual_network_type = optional(string)
    sku = object({
      capacity = optional(number)
      name     = string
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
      for k, v in var.api_management_standalone_gateways : (
        can(regex("^[a-zA-Z](?:[a-zA-Z0-9-]{0,43}[a-zA-Z0-9])?$", v.name))
      )
    ])
    error_message = "The `name` must be between 1 and 45 characters long and can only include letters, numbers, and hyphens. The first character must be a letter and last character must be a letter or a number."
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        contains(["WorkspaceGatewayPremium"], v.sku.name)
      )
    ])
    error_message = "must be one of: \"WorkspaceGatewayPremium\""
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        v.sku.capacity == null || (v.sku.capacity >= 1)
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        v.backend_subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.backend_subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_standalone_gateways : (
        v.virtual_network_type == null || (contains(["External", "Internal"], v.virtual_network_type))
      )
    ])
    error_message = "must be one of: \"External\", \"Internal\""
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

