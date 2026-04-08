terraform {
  required_providers {
    hpe = {
      source  = "HPE/hpe"
      version = ">= 1.2.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9.0"
    }
  }
}

provider "hpe" {
  morpheus {
    url      = var.morpheus_url
    username = var.morpheus_username
    password = var.morpheus_password
    insecure = true
  }
}

provider "time" {}
