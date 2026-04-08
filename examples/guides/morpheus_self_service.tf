# --- 1. Spec Template (Referência ao Git) ---

resource "hpe_morpheus_spec_template_terraform" "azure_nginx_spec_v3" {
  name        = "Azure VM Nginx v3 (Git)"
  source_type = "repository"
  
  repository_id = 11 
  spec_path     = "./examples/guides/azure_nginx_vm.tf"
  version_ref   = "master"
}

# --- 2. Option Lists (Listas Dinâmicas) ---

resource "hpe_morpheus_option_list_api" "azure_clouds_list" {
  name           = "azure_clouds_list"
  description    = "Lista dinâmica de nuvens Azure"
  option_list    = "clouds"
  # Filtro para retornar apenas nuvens do tipo Azure
  translation_script = <<EOF
var results = [];
var zones = data.zones || data || [];
for(var x=0; x < zones.length; x++) {
  var zoneTypeCode = (zones[x].zoneType && zones[x].zoneType.code) ? zones[x].zoneType.code : '';
  if(zoneTypeCode == 'azure' || zoneTypeCode == 'azureStack') {
    results.push({name: zones[x].name, value: zones[x].id});
  }
}
EOF
}

resource "hpe_morpheus_option_list_api" "azure_service_plans_list" {
  name        = "azure_service_plans_list"
  description = "Lista dinâmica de Service Plans Azure"
  option_list = "servicePlans"

  translation_script = <<EOF
var results = [];
var plans = data.servicePlans || data.plans || data || [];
for (var i = 0; i < plans.length; i++) {
  var provisionCode = '';
  if (plans[i].provisionType && plans[i].provisionType.code) {
    provisionCode = plans[i].provisionType.code;
  } else if (plans[i].provisionTypeCode) {
    provisionCode = plans[i].provisionTypeCode;
  }

  if (provisionCode === '' || provisionCode === 'azure') {
    results.push({name: plans[i].name, value: plans[i].id});
  }
}
EOF
}

resource "hpe_morpheus_option_list_api" "azure_environments_list" {
  name        = "azure_environments_list"
  description = "Lista dinâmica de ambientes"
  option_list = "environments"
}

resource "hpe_morpheus_option_list_api" "azure_networks_list" {
  name        = "azure_networks_list"
  description = "Lista dinâmica de redes da nuvem selecionada"
  option_list = "instanceNetworks"
  # Script vazio explícito para sobrescrever o script inválido anterior armazenado no Morpheus
  # (o bare 'return' é inválido no GraalVM e causa SyntaxError ao carregar o formulário)
  request_script = ""
}

resource "hpe_morpheus_option_list_api" "azure_resource_pools_list" {
  name        = "azure_resource_pools_list"
  description = "Lista dinamica de Resource Pools Azure"
  option_list = "resourcePools"
  request_script = <<EOF
(function() {
  var cloudId = (typeof inputs !== 'undefined' && inputs && inputs['azure_cloud_id']) ? inputs['azure_cloud_id'] : null;
  if (cloudId) { return { zoneId: cloudId }; }
  return {};
})();
EOF
}

# --- 3. Option Types (Campos da Interface) ---

resource "hpe_morpheus_option_type_select_list" "azure_cloud_select" {
  name             = "azure_cloud_select"
  description      = "Seletor Dinâmico de Nuvem Azure"
  field_name       = "azure_cloud_id"
  field_label      = "Selecionar Nuvem Azure"
  option_list_id   = hpe_morpheus_option_list_api.azure_clouds_list.id
  required         = true
}

resource "hpe_morpheus_option_type_select_list" "azure_service_plan_select" {
  name            = "azure_service_plan_select"
  description     = "Seletor Dinâmico de Service Plan Azure"
  field_name      = "servicePlanId"
  field_label     = "Selecionar Service Plan"
  option_list_id  = hpe_morpheus_option_list_api.azure_service_plans_list.id
  required        = true
}

resource "hpe_morpheus_option_type_select_list" "azure_environment_select" {
  name            = "azure_environment_select"
  description     = "Seletor Dinâmico de Ambiente"
  field_name      = "instanceContext"
  field_label     = "Selecionar Ambiente"
  option_list_id  = hpe_morpheus_option_list_api.azure_environments_list.id
  required        = true
}

resource "hpe_morpheus_option_type_select_list" "azure_network_select" {
  name            = "azure_network_select"
  description     = "Seletor Dinâmico de Rede"
  field_name      = "networkId"
  field_label     = "Selecionar Rede"
  option_list_id  = hpe_morpheus_option_list_api.azure_networks_list.id
  dependent_field = "azure_cloud_id"
  required        = true
}

resource "hpe_morpheus_option_type_select_list" "azure_resource_pool_select" {
  name            = "azure_resource_pool_select"
  description     = "Seletor Dinamico de Resource Pool Azure"
  field_name      = "resourcePoolId"
  field_label     = "Selecionar Resource Pool"
  option_list_id  = hpe_morpheus_option_list_api.azure_resource_pools_list.id
  dependent_field = "azure_cloud_id"
  required        = true
}

resource "hpe_morpheus_option_type_text" "azure_vm_name_option" {
  name         = "azure_vm_name"
  description  = "Nome para Tag/Interno da VM na Azure"
  field_name   = "customOptions.azure_vm_name"
  export_meta  = true
  field_label  = "Azure VM Name (Tag)"
  required     = true
}

# --- 3. Instance Layout (Definição Técnica) ---

resource "hpe_morpheus_instance_type_layout" "azure_nginx_layout_v3" {
  name             = "Ubuntu 22.04 with Nginx (Azure v3)"
  instance_type_id = hpe_morpheus_instance_type.nginx_service_v3.id
  
  spec_template_ids = [hpe_morpheus_spec_template_terraform.azure_nginx_spec_v3.id]
  
  # Option Types associados (Seletor + Nome)
  option_type_ids = [
    hpe_morpheus_option_type_select_list.azure_cloud_select.id,
    hpe_morpheus_option_type_select_list.azure_service_plan_select.id,
    hpe_morpheus_option_type_select_list.azure_environment_select.id,
    hpe_morpheus_option_type_select_list.azure_network_select.id,
    hpe_morpheus_option_type_text.azure_vm_name_option.id
  ]

  lifecycle {
    ignore_changes = [
      option_type_ids,
      spec_template_ids,
    ]
  }
  
  technology = "azure"
  version    = "3.0"
}

# --- 4. Instance Type (Item do Catálogo Base) ---

resource "hpe_morpheus_instance_type" "nginx_service_v3" {
  name               = "Azure Nginx VM Service v3"
  code               = "azure-nginx-v3"
  description        = "Provisionamento automatizado v3 - Estável"
  category           = "web"
  visibility         = "public"
  environment_prefix = "AZURE_NGINX"
}

# --- 5. Item de Catálogo (Tipo: INSTANCIA para Nome Nativo) ---

resource "hpe_morpheus_catalog_item_instance" "azure_nginx_catalog_v3" {
  name        = "Azure Nginx VM v3"
  description = "Provisionamento automático de VM Azure com Nginx (v3 snake_case)"
  
  enabled    = true
  featured   = true
  visibility = "public"
  
  # O layout, grupo e cloud devem ser passados via config JSON para evitar erros de validação
  config = jsonencode({
    type = hpe_morpheus_instance_type.nginx_service_v3.code
    instanceType = {
      id   = tonumber(hpe_morpheus_instance_type.nginx_service_v3.id)
      code = hpe_morpheus_instance_type.nginx_service_v3.code
    }
    typeId = tonumber(hpe_morpheus_instance_type.nginx_service_v3.id)
    instanceTypeId = tonumber(hpe_morpheus_instance_type.nginx_service_v3.id)
    layout = {
      id = hpe_morpheus_instance_type_layout.azure_nginx_layout_v3.id
    }
    instanceTypeLayout = tostring(hpe_morpheus_instance_type_layout.azure_nginx_layout_v3.id)
    layoutId = tonumber(hpe_morpheus_instance_type_layout.azure_nginx_layout_v3.id)
    plan = {
      id = data.hpe_morpheus_service_plan.minimum_plan.id
    }
    servicePlan = {
      id = data.hpe_morpheus_service_plan.minimum_plan.id
    }
    servicePlanId = data.hpe_morpheus_service_plan.minimum_plan.id
    instanceContext = "dev"
    resourcePool = {
      id = tonumber(data.hpe_morpheus_resource_pool.azure_poc_pool.id)
    }
    pool = {
      id = tonumber(data.hpe_morpheus_resource_pool.azure_poc_pool.id)
    }
    resourcePoolId = tonumber(data.hpe_morpheus_resource_pool.azure_poc_pool.id)
    group = {
      id = data.hpe_morpheus_group.hybrid_cloud.id
    }
    cloud = {
      id = data.hpe_morpheus_cloud.azure_poc.id
    }
  })

  # Em itens de INSTÂNCIA, os Option Types são importados do Layout automaticamente
  option_type_ids = [
    hpe_morpheus_option_type_select_list.azure_cloud_select.id,
    hpe_morpheus_option_type_select_list.azure_service_plan_select.id,
    hpe_morpheus_option_type_select_list.azure_environment_select.id,
    hpe_morpheus_option_type_select_list.azure_network_select.id,
    hpe_morpheus_option_type_select_list.azure_resource_pool_select.id,
    hpe_morpheus_option_type_text.azure_vm_name_option.id
  ]
}
