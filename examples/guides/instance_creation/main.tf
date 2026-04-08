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
    url          = var.morpheus_url
    access_token = var.morpheus_token
  }
}

resource "hpe_morpheus_vsphere_instance" "demo_vm" {
  name          = "TF-HPE-Demo"
  description   = "Terraform instance example using HPE Provider"
  cloud_id      = data.hpe_morpheus_cloud.vsphere.id
  group_id      = data.hpe_morpheus_group.all.id
  instance_type_code = "centos"
  layout_code        = "centos-7.5-vmdk"
  plan_id            = data.hpe_morpheus_plan.small.id
  environment_code   = "dev"
  
  # Interfaces agora seguem o padrão do provedor HPE
  interfaces {
    network_id = data.hpe_morpheus_network.primary.id
  }

  tags = {
    owner = "sre-team"
    project = "loonar"
  }

  evar {
    name   = "APP_ENV"
    value  = "production"
    export = true
  }
}