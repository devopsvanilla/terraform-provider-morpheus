terraform {
  required_providers {
    morpheus = {
      source  = "gomorpheus/morpheus"
      version = "0.12.0"
    }
  }
}

provider "morpheus" {
  url              = "https://yourmorpheus"
  tenant_subdomain = "Hybrid Cloud"
  username         = "xxxxx.xxxxxx"
  password         = "xxxxxx@xxxxxxx"
}
