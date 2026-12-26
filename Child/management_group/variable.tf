variable "mg_level1" {
  description = "Top-level Management Groups directly under Tenant Root Group"
  type = map(object({
    name         = string
    display_name = string
  }))
  default = {}
}

variable "mg_level2" {
  description = "Child Management Groups under Level-1 Management Groups"
  type = map(object({
    name          = string
    display_name  = string
    parent_mg_key = string
  }))
  default = {}
}

variable "mg_subscription_association" {
  description = "Optional mapping of subscriptions to Management Groups"
  type = map(object({
    mg_key          = string
    subscription_id = string
  }))
  default = {}
}
