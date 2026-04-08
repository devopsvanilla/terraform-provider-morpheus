variable "morpheus_url" {
  type        = string
  description = "A URL base da instância Morpheus"
}

variable "morpheus_username" {
  type        = string
  description = "Morpheus API Username"
}

variable "morpheus_password" {
  type        = string
  description = "Morpheus API Password"
  sensitive   = true
}
