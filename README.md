# Terraform Provider for Morpheus

> **Sobre este repositório / About this repository**
>
> Este repositório é utilizado para exemplificar o uso do provedor Terraform para o **HPE Morpheus Data Enterprise**.
> Ele contém exemplos práticos de configuração de infraestrutura como código (IaC) utilizando tanto o provedor legado
> (`gomorpheus/morpheus`) quanto o novo provedor oficial da HPE (`HPE/hpe`).
>
> *This repository contains practical examples for using the Terraform provider with HPE Morpheus Data Enterprise,
> covering both the legacy community provider and the modern officially-supported HPE provider.*

---

# Deprecation Notice:
The Morpheus provider is officially deprecated and will reach End-of-Life (EOL) **August 1st 2026**.

To provide a more robust and feature-rich experience, we are transitioning all development from this community supported provider to the new officially supported HPE provider.

- **Maintenance Policy**: We will continue to review new Issues and Pull Requests for the legacy Morpheus provider during this transition. However, please note that all new features and significant improvements will be implemented exclusively in HPE. Changes will not be backported.
---

# Índice de Soluções (DevOps)

| Solução | Descrição | Documentação |
|---|---|---|
| **Provedor HPE (Moderno)** | Guia de integração utilizando o novo provedor oficial da HPE. | [README-HPE-INTEGRATION.md](README-HPE-INTEGRATION.md) |
| **Guia de Implantação** | Passo a passo de execução via console UI do Morpheus. | [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) |
| **Provedor Legado** | Documentação do provedor Legado (Deprecated). | [Docs Internas](docs/guides/getting_started.md) |
| **Guia Técnico HPE** | Detalhamento de autenticação e blocos dinâmicos. | [docs/HPE_INTEGRATION_GUIDE.md](docs/HPE_INTEGRATION_GUIDE.md) |

---

## Estrutura do Repositório e Exemplos / Repository Structure and Examples

```
terraform-provider-morpheus/
├── examples/
│   ├── guides/
│   │   ├── providers.tf                   # Configuração do provedor HPE com variáveis
│   │   ├── variables.tf                   # Variáveis de autenticação (url, username, password)
│   │   ├── azure_nginx_vm.tf              # Exemplo completo: VM Azure com Nginx via HPE Provider
│   │   ├── morpheus_self_service.tf       # Catálogo self-service: OptionLists, OptionTypes, Layouts, Instance Types e Catalog Items
│   │   ├── getting_started/
│   │   │   ├── provider.tf                # Configuração mínima do provedor legado (gomorpheus/morpheus)
│   │   │   └── environment.tf             # Primeiro recurso: criação de um Morpheus Environment
│   │   ├── instance_creation/
│   │   │   └── main.tf                    # Criação de instância vSphere usando provedor HPE
│   │   └── sharing_output_data/
│   │       ├── setup.tf                   # Provedor legado + leitura de segredos via Cypher
│   │       ├── output.tf                  # Criação de arquivos e escrita de hashes no Cypher
│   │       └── input.tf                   # Usuários, papéis e políticas de acesso ao Cypher
├── docs/
│   ├── index.md                           # Documentação do provedor (legacy + HPE)
│   ├── DEPLOYMENT.md                      # Guia de implantação via console Morpheus UI
│   ├── HPE_INTEGRATION_GUIDE.md           # Guia técnico: autenticação e migração de estado
│   ├── guides/
│   │   ├── getting_started.md             # Guia de início rápido (provedor legado)
│   │   ├── auth.md                        # Métodos de autenticação suportados
│   │   └── sharing_output_data.md         # Guia de compartilhamento de saídas via Cypher
│   ├── resources/                         # Documentação de cada recurso suportado
│   └── data-sources/                      # Documentação de cada data source suportado
├── morpheus/                              # Código-fonte Go do provedor legado
├── README-HPE-INTEGRATION.md             # Guia de integração com o provedor HPE (moderno)
└── provider.tf                            # Exemplo de configuração do provedor legado
```

---

## Exemplos de Utilização / Usage Examples

### 1. Início Rápido — Provedor Legado (`gomorpheus/morpheus`)
**Localização:** [`examples/guides/getting_started/`](examples/guides/getting_started/)

Demonstra a configuração mínima para começar a usar o provedor legado e criar o primeiro recurso (um ambiente Morpheus).

```hcl
# examples/guides/getting_started/provider.tf
terraform {
  required_providers {
    morpheus = {
      source  = "gomorpheus/morpheus"
      version = "0.12.0"
    }
  }
}

provider "morpheus" {
  url      = "https://your-morpheus-instance.example.com"
  username = "your_username"
  password = "your_password"
}
```

```hcl
# examples/guides/getting_started/environment.tf
resource "morpheus_environment" "tfdemo" {
  active      = true
  code        = "tfdemo"
  description = "Terraform provider demo environment"
  name        = "TFDemo"
}
```

---

### 2. Provedor HPE Moderno — Configuração Básica
**Localização:** [`examples/guides/providers.tf`](examples/guides/providers.tf) + [`examples/guides/variables.tf`](examples/guides/variables.tf)

Configuração do provedor HPE com variáveis de ambiente para autenticação segura.

```hcl
# examples/guides/providers.tf
# Note: 'HPE/hpe' is the official Terraform Registry source for the HPE provider,
# which includes full Morpheus Data Enterprise support (replaces gomorpheus/morpheus).
terraform {
  required_providers {
    hpe = {
      source  = "HPE/hpe"  # Official HPE provider: registry.terraform.io/providers/HPE/hpe
      version = ">= 1.2.0"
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
```

---

### 3. VM Azure com Nginx — Provisionamento Automatizado
**Localização:** [`examples/guides/azure_nginx_vm.tf`](examples/guides/azure_nginx_vm.tf)

Exemplo completo de provisionamento de uma VM Linux no Azure com Nginx, utilizando o provedor HPE. Inclui:
- **Data Sources dinâmicos**: descoberta automática de nuvem, grupo, plano e resource pool
- **Task Shell Script**: instalação automática do Nginx pós-provisionamento
- **Provisioning Workflow**: encadeamento de tarefas em fases de provisionamento
- **Instância Azure**: criação da VM com interfaces de rede, tags e contexto de ambiente

```hcl
# Descoberta dinâmica da nuvem Azure
data "hpe_morpheus_cloud" "azure_poc" {
  name = "PoC_K8S"
}

# Task para instalar Nginx
resource "hpe_morpheus_task_shell_script" "install_nginx" {
  name           = "instalar-nginx-azure"
  source_type    = "local"
  script_content = "#!/bin/bash\nsudo apt-get update && sudo apt-get install -y nginx"
  execute_target = "remote"
  sudo           = true
}

# Criação da instância (controlada por variável)
resource "hpe_morpheus_instance" "nginx_vm_azure" {
  count    = var.create_azure_instance ? 1 : 0
  name     = var.azure_vm_name
  cloud_id = local.effective_azure_cloud_id
  # ...
}
```

---

### 4. Catálogo Self-Service — Portal de Provisionamento
**Localização:** [`examples/guides/morpheus_self_service.tf`](examples/guides/morpheus_self_service.tf)

Configura um item de catálogo completo para self-service no Morpheus, incluindo:
- **Spec Template Terraform**: referência ao código Git para o Blueprint
- **Option Lists dinâmicas**: listas de nuvens, service plans, ambientes, redes e resource pools via API do Morpheus
- **Option Types**: campos de formulário para seleção na UI (dropdowns, texto livre)
- **Instance Layout**: layout técnico da instância associado a spec templates e option types
- **Instance Type**: tipo base do item de catálogo
- **Catalog Item**: publicação no catálogo para provisionamento por usuários finais

---

### 5. Criação de Instância vSphere — Provedor HPE
**Localização:** [`examples/guides/instance_creation/main.tf`](examples/guides/instance_creation/main.tf)

Demonstra a criação de uma instância VMware vSphere usando o provedor HPE com interfaces de rede, tags e variáveis de ambiente (evars).

```hcl
resource "hpe_morpheus_vsphere_instance" "demo_vm" {
  name               = "TF-HPE-Demo"
  cloud_id           = data.hpe_morpheus_cloud.vsphere.id
  group_id           = data.hpe_morpheus_group.all.id
  instance_type_code = "centos"
  layout_code        = "centos-7.5-vmdk"

  interfaces {
    network_id = data.hpe_morpheus_network.primary.id
  }

  tags = {
    owner   = "sre-team"
    project = "loonar"
  }

  evar {
    name   = "APP_ENV"
    value  = "production"
    export = true
  }
}
```

---

### 6. Compartilhamento de Dados via Cypher — Provedor Legado
**Localização:** [`examples/guides/sharing_output_data/`](examples/guides/sharing_output_data/)

Demonstra como compartilhar dados entre workspaces Terraform usando o Cypher (cofre de segredos do Morpheus):
- **`output.tf`**: cria arquivos e armazena seus hashes MD5 como segredos no Cypher
- **`input.tf`**: lê segredos do Cypher e os usa como saídas do Terraform
- **`setup.tf`**: configura usuários, papéis e políticas de acesso ao Cypher

```hcl
# Escrevendo para o Cypher (output.tf)
resource "morpheus_cypher_secret" "foo_hash_cypher_secret" {
  key   = "exampleworkspace/foo_hash"
  value = local_file.foo.content_md5
}

# Lendo do Cypher (input.tf)
data "morpheus_cypher_secret" "shared_test" {
  key = "exampleworkspace/foo_hash"
}

output "test" {
  value = data.morpheus_cypher_secret.shared_test.value
}
```

---

## Fluxo de Trabalho Recomendado / Recommended Workflow

```
1. Clone o repositório
2. Configure as variáveis em terraform.tfvars ou via variáveis de ambiente
3. Execute terraform init
4. Execute terraform plan para revisar as mudanças
5. Execute terraform apply para aplicar
```

Para implantação via console Morpheus (self-service), consulte o [Guia de Implantação](docs/DEPLOYMENT.md).

---



[![GitHub tag (latest SemVer)](https://img.shields.io/github/v/tag/gomorpheus/terraform-provider-morpheus?label=release)](https://github.com/gomorpheus/terraform-provider-morpheus/releases) [![license](https://img.shields.io/github/license/gomorpheus/terraform-provider-morpheus.svg)]()

<img src="https://morpheusdata.com/wp-content/uploads/2020/04/morpheus-logo-v2.svg" width="300px">

- Website: https://www.morpheusdata.com/
- Docs: [Morpheus Documentation](https://docs.morpheusdata.com)

This is the Terraform provider for the Morpheus Data Cloud Management Platform (CMP). It interfaces with the [Morpheus API](https://apidocs.morpheusdata.com/) using the morpheus-go-sdk client. Like all [Terraform Providers](https://github.com/terraform-providers/), it is written in Go.

This is being developed in conjunction with [morpheus-go-sdk](https://github.com/gomorpheus/morpheus-go-sdk).  

## Support
------------
The Morpheus Terraform provider uses a community support model. Morpheus welcomes pull requests and responds to issues on a best-effort basis.

**Reporting an issue**

If you an encounter an issue with the Terraform provider, create a new issue in this GitHub repository.

https://github.com/gomorpheus/terraform-provider-morpheus/issues

## Requirements
------------

* [Terraform](https://www.terraform.io/) | 0.13+
* [Go](https://golang.org/dl/) 1.22 (to build the provider plugin)


## Getting Started
---------------------

The best way to get started using the Morpheus Terraform provider is by following the [getting started guide](docs/guides/getting_started.md).

## Supported Resources
----------------------

The following list of resources are supported by the Morpheus Terraform provider:

| Resource Name                                                                                   | Description                                                                                                                          |
|-------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------|
| [morpheus_active_directory_identity_source](docs/resources/active_directory_identity_source.md) | Morpheus active directory identity source resource                                                                                   |
| [morpheus_ansible_integration](docs/resources/ansible_integration.md)                           | Morpheus ansible_integration resource                                                                                                |
| [morpheus_ansible_playbook_task](docs/resources/ansible_playbook_task.md)                       | Morpheus ansible playbook automation task resource                                                                                   |
| [morpheus_ansible_tower_integration](docs/resources/ansible_tower_integration.md)               | Morpheus ansible tower integration resource                                                                                          |
| [morpheus_ansible_tower_task](docs/resources/ansible_tower_task.md)                             | Morpheus ansible tower task resource                                                                                                 |
| [morpheus_api_option_list](docs/resources/api_option_list.md)                                   | Morpheus api_option_list resource                                                                                                    |
| [morpheus_app_blueprint_catalog_item](docs/resources/app_blueprint_catalog_item.md)             | Morpheus app_blueprint_catalog_item resource                                                                                         |
| [morpheus_arm_app_blueprint](docs/resources/arm_app_blueprint.md)                               | Morpheus ARM app blueprint resource                                                                                                  |
| [morpheus_arm_spec_template](docs/resources/arm_spec_template.md)                               | Morpheus ARM spec template resource                                                                                                  |
| [morpheus_aws_cloud](docs/resources/aws_cloud.md)                                               | Morpheus AWS cloud integration resource                                                                                              |
| [morpheus_backup_creation_policy](docs/resources/backup_creation_policy.md)                     | Morpheus backup creation policy resource                                                                                             |
| [morpheus_backup_setting](docs/resources/backup_setting.md)                                     | Morpheus backup setting resource                                                                                                     |
| [morpheus_boot_script](docs/resources/boot_script.md)                                           | Morpheus boot script resource                                                                                                        |
| [morpheus_budget_policy](docs/resources/budget_policy.md)                                       | Morpheus budget policy resource                                                                                                      |
| [morpheus_checkbox_option_type](docs/resources/checkbox_option_type.md)                         | Morpheus checkbox option type resource                                                                                               |
| [morpheus_cloud_formation_app_blueprint](docs/resources/cloud_formation_app_blueprint.md)       | Morpheus Cloud Formation app blueprint resource                                                                                      |
| [morpheus_cloud_formation_spec_template](docs/resources/cloud_formation_spec_template.md)       | Morpheus Cloud Formation spec template resource                                                                                      |
| [morpheus_cluster_layout](docs/resources/cluster_layout.md)                                     | Morpheus cluster layout resource                                                                                                     |
| [morpheus_cluster_resource_name_policy](docs/resources/cluster_resource_name_policy.md)         | Morpheus cluster resource name policy resource                                                                                       |
| [morpheus_contact](docs/resources/morpheus_contact.md)                                          | Morpheus contact resource                                                                                                            |
| [morpheus_docker_registry_integration](docs/resources/docker_registry_integration.md)           | Morpheus docker_registry_integration resource                                                                                        |
| [morpheus_cypher_access_policy](docs/resources/cypher_access_policy.md)                         | Morpheus cypher access policy resource                                                                                               |
| [morpheus_delayed_delete_policy](docs/resources/delayed_delete_policy.md)                       | Morpheus delayed delete policy resource                                                                                              |
| [morpheus_email_task](docs/resources/email_task.md)                                             | Morpheus email task resource                                                                                                         |
| [morpheus_environment](docs/resources/environment.md)                                           | Morpheus environment resource                                                                                                        |
| [morpheus_execute_schedule](docs/resources/execute_schedule.md)                                 | Morpheus execute schedule resource                                                                                                   |
| [morpheus_file_template](docs/resources/file_template.md)                                       | Morpheus file template resource                                                                                                      |
| [morpheus_git_integration](docs/resources/git_integration.md)                                   | Morpheus git_integration resource                                                                                                    |
| [morpheus_groovy_task](docs/resources/groovy_script_task.md)                                    | Morpheus groovy script task resource                                                                                                 |
| [morpheus_group](docs/resources/group.md)                                                       | Morpheus group resource                                                                                                              |
| [morpheus_guidance_setting](docs/resources/guidance_setting.md)                                 | Morpheus guidance setting resource                                                                                                   |
| [morpheus_helm_app_blueprint](docs/resources/helm_app_blueprint.md)                             | Morpheus HELM app blueprint resource                                                                                                 |
| [morpheus_helm_spec_template](docs/resources/helm_spec_template.md)                             | Morpheus HELM spec template resource                                                                                                 |
| [morpheus_hidden_option_type](docs/resources/hidden_option_type.md)                             | Morpheus hidden option type resource                                                                                                 |
| [morpheus_hostname_policy](docs/resources/hostname_policy.md)                                   | Morpheus hostname policy resource                                                                                                    |
| [morpheus_instance_catalog_item](docs/resources/instance_catalog_item.md)                       | Morpheus instance_catalog_item resource                                                                                              |
| [morpheus_instance_layout](docs/resources/instance_layout.md)                                   | Morpheus instance_layout resource                                                                                                    |
| [morpheus_instance_type](docs/resources/instance_type.md)                                       | Morpheus instance_type resource                                                                                                      |
| [morpheus_kubernetes_app_blueprint](docs/resources/kubernetes_app_blueprint.md)                 | Morpheus Kubernetes app blueprint resource                                                                                           |
| [morpheus_kubernetes_spec_template](docs/resources/kubernetes_spec_template.md)                 | Morpheus Kubernetes spec template resource                                                                                           |
| [morpheus_javascript_task](docs/resources/javascript_task.md)                                   | Morpheus javascript task resource                                                                                                    |
| [morpheus_library_script_task](docs/resources/library_script_task.md)                           | Morpheus library script task resource                                                                                                |
| [morpheus_library_template_task](docs/resources/library_template_task.md)                       | Morpheus library template task resource                                                                                              |
| [morpheus_manual_option_list](docs/resources/manual_option_list.md)                             | Morpheus manual option list resource                                                                                                 |
| [morpheus_max_containers_policy](docs/resources/max_containers_policy.md)                       | Morpheus max containers policy resource                                                                                              |
| [morpheus_max_cores_policy](docs/resources/max_cores_policy.md)                                 | Morpheus max cores policy resource                                                                                                   |
| [morpheus_max_hosts_policy](docs/resources/max_hosts_policy.md)                                 | Morpheus max hosts policy resource                                                                                                   |
| [morpheus_max_memory_policy](docs/resources/max_memory_policy.md)                               | Morpheus max memory policy resource                                                                                                  |
| [morpheus_max_storage_policy](docs/resources/max_storage_policy.md)                             | Morpheus max storage policy resource                                                                                                 |
| [morpheus_max_vms_policy](docs/resources/max_vms_policy.md)                                     | Morpheus max vms policy resource                                                                                                     |
| [morpheus_monitoring_setting](docs/resources/monitoring_setting.md)                             | Morpheus monitoring setting resource                                                                                                 |
| [morpheus_motd_policy](docs/resources/motd_policy.md)                                           | Morpheus message of the day policy resource                                                                                          |
| [morpheus_network_domain](docs/resources/network_domain.md)                                     | Morpheus network domain resource                                                                                                     |
| [morpheus_network_quota_policy](docs/resources/network_quota_policy.md)                         | Morpheus network quota policy resource                                                                                               |
| [morpheus_node_type](docs/resources/node_type.md)                                               | Morpheus node_type resource                                                                                                          |
| [morpheus_number_option_type](docs/resources/number_option_type.md)                             | Morpheus number option type resource                                                                                                 |
| [morpheus_operational_workflow](docs/resources/operational_workflow.md)                         | Morpheus operational automation workflow resource                                                                                    |
| [morpheus_password_option_type](docs/resources/password_option_type.md)                         | Morpheus password option type resource                                                                                               |
| [morpheus_power_schedule_policy](docs/resources/power_schedule_policy.md)                       | Morpheus power schedule policy resource                                                                                              |
| [morpheus_powershell_script_task](docs/resources/powershell_script_task.md)                     | Morpheus powershell script task resource                                                                                             |
| [morpheus_preseed_script](docs/resources/preseed_script.md)                                     | Morpheus preseed script resource                                                                                                     |
| [morpheus_price](docs/resources/price.md)                                                       | Morpheus price resource                                                                                                              |
| [morpheus_price_set](docs/resources/price_set.md)                                               | Morpheus price set resource                                                                                                          |
| [morpheus_provisiong_setting](docs/resources/provisioning_setting.md)                           | Morpheus provisioning setting resource                                                                                               |
| [morpheus_provisiong_workflow](docs/resources/provisioning_workflow.md)                         | Morpheus provisioning automation workflow resource                                                                                   |
| [morpheus_puppet_integration](docs/resources/puppet_integration.md)                             | Morpheus puppet integration resource                                                                                                 |
| [morpheus_python_script_task](docs/resources/python_script_task.md)                             | Morpheus python script automation task resource                                                                                      |
| [morpheus_radio_list_option_type](docs/resources/radio_list_option_type.md)                     | Morpheus radio list option type resource                                                                                             |
| [morpheus_resource_pool_group](docs/resources/resource_pool_group.md)                           | Morpheus resource pool group resource                                                                                                |
| [morpheus_rest_option_list](docs/resources/rest_option_list.md)                                 | Morpheus REST API option list resource                                                                                               |
| [morpheus_restart_task](docs/resources/restart_task.md)                                         | Morpheus restart task resource                                                                                                       |
| [morpheus_router_quota_policy](docs/resources/router_quota_policy.md)                           | Morpheus router quota policy resource for configuring router quotas based upon the group, cloud, role, user or globally              |
| [morpheus_ruby_script_task](docs/resources/ruby_script_task.md)                                 | Morpheus ruby script task resource                                                                                                   |
| [morpheus_scale_threshold](docs/resources/scale_threshold.md)                                   | Morpheus scale threshold resource                                                                                                    |
| [morpheus_script_template](docs/resources/script_template.md)                                   | Morpheus script template resource                                                                                                    |
| [morpheus_select_list_option_type](docs/resources/select_list_option_type.md)                   | Morpheus select list option type resource                                                                                            |
| [morpheus_service_plan](docs/resources/service_plan.md)                                         | Morpheus service plan resource                                                                                                       |
| [morpheus_shell_script_task](docs/resources/shell_script_task.md)                               | Morpheus shell script task resource                                                                                                  |
| [morpheus_tag_policy](docs/resources/tag_policy.md)                                             | Morpheus tag policy resource                                                                                                         |
| [morpheus_task_job](docs/resources/task_job.md)                                                 | Morpheus task job resource for scheduling automation tasks                                                                           |
| [morpheus_tenant](docs/resources/tenant.md)                                                     | Morpheus tenant resource                                                                                                             |
| [morpheus_terraform_app_blueprint](docs/resources/terraform_app_blueprint.md)                   | Morpheus Terraform app blueprint resource                                                                                            |
| [morpheus_terraform_spec_template](docs/resources/terraform_spec_template.md)                   | Morpheus Terraform spec template resource                                                                                            |
| [morpheus_text_option_type](docs/resources/text_option_type.md)                                 | Morpheus text option type resource                                                                                                   |
| [morpheus_textarea_option_type](docs/resources/textarea_option_type.md)                         | Morpheus text area option type resource                                                                                              |
| [morpheus_typeahead_option_type](docs/resources/typeahead_option_type.md)                       | Morpheus typeahead option type resource                                                                                              |
| [morpheus_user_creation_policy](docs/resources/user_creation_policy.md)                         | Morpheus user creation policy resource for configuring user creation based upon the group, cloud, role, user or globally             |
| [morpheus_user_group_creation_policy](docs/resources/user_group_creation_policy.md)             | Morpheus user group creation policy resource for configuring user group creation based upon the group, cloud, role, user or globally |
| [morpheus_user_role](docs/resources/user_role.md)                                               | Morpheus user role resource                                                                                                          |
| [morpheus_vro_integration](docs/resources/vro_integration.md)                                   | Morpheus VMware vRealize Orchestrator integration resource                                                                           |
| [morpheus_vro_task](docs/resources/vro_task.md)                                                 | Morpheus VMware vRealize Orchestrator task resource                                                                                  |
| [morpheus_vsphere_cloud](docs/resources/vsphere_cloud.md)                                       | Morpheus VMware vSphere cloud resource                                                                                               |
| [morpheus_vsphere_instance](docs/resources/vsphere_instance.md)                                 | Morpheus VMware vSphere instance resource                                                                                            |
| [morpheus_wiki_page](docs/resources/wiki_page.md)                                               | Morpheus wiki page resource for creating and managing wiki pages                                                                     |
| [morpheus_workflow_catalog_item](docs/resources/workflow_catalog_item.md)                       | Morpheus workflow catalog item resource for creating and managing operational workflow catalog items                                 |
| [morpheus_workflow_policy](docs/resources/workflow_policy.md)                                   | Morpheus workflow policy resource for assigning a workflow to a group, cloud, role, user or globally                                 |
| [morpheus_write_attributes_task](docs/resources/write_attributes_task.md)                       | Morpheus write attributes task resource for storing values from XaaS instance phases                                                 |

## Supported Data Sources
----------------------

The following list of data sources are supported by the Morpheus Terraform provider:

| Data Source Name | Description |
|------------------|-------------|
| [morpheus_ansible_tower_inventory](docs/data-sources/ansible_tower_inventory.md) | Morpheus ansible tower inventory data source |
| [morpheus_ansible_tower_job_template](docs/data-sources/ansible_tower_job_template.md) | Morpheus ansible tower job template data source |
| [morpheus_blueprint](docs/data-sources/blueprint.md) | Morpheus blueprint data source |
| [morpheus_budget](docs/data-sources/budget.md) | Morpheus budget data source |
| [morpheus_cloud](docs/data-sources/cloud.md) | Morpheus cloud data source |
| [morpheus_contact](docs/data-sources/contact.md) | Morpheus contact data source |
| [morpheus_credential](docs/data-sources/credential.md) | Morpheus credential data source |
| [morpheus_environment](docs/data-sources/environment.md) | Morpheus environment data source|
| [morpheus_execute_schedule](docs/data-sources/execute_schedule.md) | Morpheus execute schedule data source |
| [morpheus_file_template](docs/data-sources/file_template.md) | Morpheus file template data source |
| [morpheus_group](docs/data-sources/group.md) | Morpheus group data source |
| [morpheus_instance_layout](docs/data-sources/instance_layout.md) | Morpheus isntance layout data source |
| [morpheus_instance_type](docs/data-sources/instance_type.md) | Morpheus instance type data source |
| [morpheus_integration](docs/data-sources/integration.md) | Morpheus integration data source |
| [morpheus_job](docs/data-sources/job.md) | Morpheus job data source |
| [morpheus_network](docs/data-sources/network.md) | Morpheus network data source |
| [morpheus_network_group](docs/data-sources/network_group.md) | Morpheus network group data source |
| [morpheus_node_type](docs/data-sources/node_type.md) | Morpheus node type data source |
| [morpheus_option_list](docs/data-sources/option_list.md) | Morpheus option list data source |
| [morpheus_option_type](docs/data-sources/option_type.md) | Morpheus option type data source |
| [morpheus_plan](docs/data-sources/plan.md) | Morpheus plan data source |
| [morpheus_policy](docs/data-sources/policy.md) | Morpheus policy data source |
| [morpheus_power_schedule](docs/data-sources/power_schedule.md) | Morpheus power schedule data source |
| [morpheus_price](docs/data-sources/price.md) | Morpheus price data source |
| [morpheus_price_set](docs/data-sources/price_set.md) | Morpheus price set data source |
| [morpheus_resource_pool](docs/data-sources/resource_pool.md) | Morpheus resources pool data source |
| [morpheus_script_template](docs/data-sources/script_template.md) | Morpheus script template data source |
| [morpheus_spec_template](docs/data-sources/spec_template.md) | Morpheus spec template data source |
| [morpheus_storage_bucket](docs/data-sources/storage_bucket.md) | Morpheus storage bucket data source |
| [morpheus_task](docs/data-sources/task.md) | Morpheus automation task data source |
| [morpheus_tenant_role](docs/data-sources/tenant_role.md) | Morpheus automation tenant role data source |
| [morpheus_tenant](docs/data-sources/tenant.md) | Morpheus automation tenant data source |
| [morpheus_user_group](docs/data-sources/user_group.md) | Morpheus user group data source |
| [morpheus_virtual_image](docs/data-sources/virtual_image.md) | Morpheus virtual image data source |
| [morpheus_vro_workflow](docs/data-sources/vro_workflow.md) | Morpheus VMware vRealize Orchestrator workflow data source |
| [morpheus_workflow](docs/data-sources/workflow.md) | Morpheus workflow data source |

## Building the provider
-------------------------

Clone repository to: `$GOPATH/src/github.com/gomorpheus/terraform-provider-morpheus`

```sh
mkdir -p $GOPATH/src/github.com/gomorpheus; cd $GOPATH/src/github.com/gomorpheus
git clone git@github.com:gomorpheus/terraform-provider-morpheus
```

As an alternative to cloning manually, you can use `go get`:

```sh
go get -v github.com/gomorpheus/terraform-provider-morpheus/...
```

Enter the provider directory.

```sh
cd $GOPATH/src/github.com/gomorpheus/terraform-provider-morpheus
```

Build the provider using `make dev`. This will place the provider onto your system in a [Terraform 0.13-compliant](https://www.terraform.io/upgrade-guides/0-13.html#in-house-providers) manner.

```bash
make dev
```

You'll need to ensure that your Terraform file contains the information necessary to find the plugin when running `terraform init`. `make dev` will use a version number of 0.0.1, so the following block will work:

```hcl
terraform {
  required_providers {
    morpheus = {
      source = "localhost/providers/morpheus"
      version = "0.0.1"
    }
  }
}
```

## Generating Docs
----------------------
From the root of the repo run:

```
go run github.com/hashicorp/terraform-plugin-docs/cmd/tfplugindocs
```

## Developing the provider
-------------------------

See the [`contributing`](contributing/) directory for more developer documentation.
