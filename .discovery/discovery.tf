terraform {
  required_providers {
    hpe = {
      source  = "HPE/hpe"
      version = ">= 1.2.0"
    }
  }
}

provider "hpe" {
  morpheus {
    url          = "https://yourmorpheus"
    username     = "xxxxx.xxxxxx"
    password     = "xxxxxx@xxxxxxx"
    insecure     = true
  }
}

data "hpe_morpheus_cloud" "poc" {
  name = "PoC_K8S"
}

data "hpe_morpheus_group" "hybrid" {
  name = "Hybrid Cloud"
}

# No HPE provider, o data source de Service Plan pode não ser exatamente esse.
# Vou tentar o data source hpe_morpheus_plan se existir (vou verificar no search web)

output "discovery" {
  value = {
    cloud_id   = data.hpe_morpheus_cloud.poc.id
    group_id   = data.hpe_morpheus_group.hybrid.id
  }
}
