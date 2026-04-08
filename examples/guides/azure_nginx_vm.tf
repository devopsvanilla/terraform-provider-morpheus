# --- Data Sources (Descoberta Dinâmica) ---

variable "azure_vm_name" {
  type        = string
  description = "Nome vindo do catálogo Morpheus (snake_case)"
  default     = "vm-nginx-azure-v3"
}

variable "azure_cloud_id" {
  type        = string
  description = "ID da Nuvem Azure vindo do Select da UI"
  default     = ""
}

variable "create_azure_instance" {
  type        = bool
  description = "Controla a criação da VM Azure no apply (true = cria a instância)"
  default     = false
}

variable "azure_network_id" {
  type        = number
  description = "ID da rede para a interface primária da VM"
  default     = 0
}

variable "azure_instance_context" {
  type        = string
  description = "Tag de ambiente exigida pelo Morpheus para criação da instância"
  default     = "dev"
}

locals {
  effective_azure_cloud_id = try(tonumber(var.azure_cloud_id), data.hpe_morpheus_cloud.azure_poc.id)
}

data "hpe_morpheus_networks" "azure_cloud_networks" {
  cloud_id = local.effective_azure_cloud_id
}

locals {
  effective_azure_network_id = var.azure_network_id > 0 ? var.azure_network_id : try(data.hpe_morpheus_networks.azure_cloud_networks.ids[0], 0)
}

data "hpe_morpheus_cloud" "azure_poc" {
  name = "PoC_K8S"
}

data "hpe_morpheus_group" "hybrid_cloud" {
  name = "Hybrid Cloud"
}

data "hpe_morpheus_service_plan" "minimum_plan" {
  name                = "Standard_B1s (1 Core, 1GB Memory)"
  provision_type_code = "azure"
}

data "hpe_morpheus_resource_pool" "azure_poc_pool" {
  cloud_id = data.hpe_morpheus_cloud.azure_poc.id
  name     = "PoC"
}

# --- 3. Automação (Provisioning Task) ---

resource "hpe_morpheus_task_shell_script" "install_nginx" {
  name        = "instalar-nginx-azure"
  source_type = "local"
  
  script_content = <<EOF
#!/bin/bash
sudo apt-get update
sudo apt-get install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
EOF

  execute_target = "remote"
  sudo           = true
}

# --- 4. Workflow (Provisioning Workflow) ---

resource "hpe_morpheus_workflow_provisioning" "nginx_workflow" {
  name        = "nginx-provisioning-workflow"
  description = "Workflow para instalação do Nginx após o provisionamento da VM"
  
  task {
    task_id    = hpe_morpheus_task_shell_script.install_nginx.id
    task_phase = "provision"
  }
}

# --- 5. Pausa para Indexação (SRE Best Practice) ---

resource "time_sleep" "wait_for_layout" {
  depends_on = [hpe_morpheus_instance_type_layout.azure_nginx_layout_v3]
  create_duration = "30s"
}

# --- Instância Azure ---

resource "hpe_morpheus_instance" "nginx_vm_azure" {
  count            = var.create_azure_instance ? 1 : 0
  name             = var.azure_vm_name
  cloud_id         = local.effective_azure_cloud_id
  group_id         = data.hpe_morpheus_group.hybrid_cloud.id
  instance_type_id = hpe_morpheus_instance_type.nginx_service_v3.id
  layout_id        = hpe_morpheus_instance_type_layout.azure_nginx_layout_v3.id
  plan_id          = data.hpe_morpheus_service_plan.minimum_plan.id
  instance_context = var.azure_instance_context
  task_set_id      = hpe_morpheus_workflow_provisioning.nginx_workflow.id
  config = {
    name           = var.azure_vm_name
    hostName       = var.azure_vm_name
    version        = "22.04"
    resourcePoolId = "default"
  }

  network_interfaces = [
    {
      network_id = local.effective_azure_network_id
      ip_mode    = "dhcp"
    }
  ]

  depends_on = [time_sleep.wait_for_layout]

  tags = [
    { name = "env", value = "poc" },
    { name = "role", value = "webserver" },
    { name = "tool", value = "terraform-hpe" }
  ]
}
