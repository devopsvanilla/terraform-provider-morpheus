# Guia Técnico: Configuração do Provedor HPE Morpheus

Este guia fornece detalhes operacionais para a configuração avançada da integração entre o Terraform e a plataforma Morpheus Data utilizando o provedor oficial da HPE.

## Arquitetura de Autenticação

O provedor HPE suporta múltiplas formas de autenticação. Em ambientes de **DevOps/SRE**, priorizamos o uso de **Access Tokens** gerados no perfil do usuário no Morpheus.

### Variáveis de Ambiente (Recomendado)
Para evitar o vazamento de segredos no código HCL, utilize as seguintes variáveis de ambiente:

```bash
export MORPHEUS_URL="https://instancia-morpheus.seu-dominio.com"
export MORPHEUS_ACCESS_TOKEN="seu-token-api-aqui"
```

### Configuração HCL (Blidado)
No arquivo `main.tf`, a configuração deve ser:

```hcl
provider "hpe" {
  morpheus {
    # As variáveis de ambiente são lidas automaticamente se não definidas aqui
    # url          = "..."
    # access_token = "..."
  }
}
```

## Configuração no Morpheus Data (Spec Templates)

Para que o próprio Morpheus execute planos Terraform que utilizam o provedor HPE (Self-Management ou Multi-Cloud Automation), siga estes passos:

1. **Adicionar o Provedor ao Código**: Certifique-se de que o repositório Git carregado no Morpheus contém o bloco `required_providers` apontando para `HPE/hpe`.
2. **Integração de Terraform**: Vá em `Infrastructure -> Integrations` e adicione ou edite sua integração de Terraform (Terraform Runtime).
3. **Versão do Terraform**: O provedor HPE exige Terraform **v1.2.0** ou superior. Garanta que a versão correta está selecionada no App Blueprint ou Spec Template.

## Blocos Complexos: O Parâmetro `config`

Uma das maiores mudanças no provedor HPE é o uso de blocos `config` dinâmicos para recursos de Cloud e Instância. Isso permite que atributos específicos de cada nuvem (ex: VMware, AWS) sejam passados como um mapa.

### Exemplo: VMware Cloud
```hcl
resource "hpe_morpheus_cloud" "vmware_cloud" {
  name       = "Cluster-VMware-Producao"
  type       = "vmware"
  visibility = "private"

  config {
    datacenter = "San-Jose-DC"
    host       = "vcenter.morpheus.com"
    username   = "administrator@vsphere.local"
    # Senhas devem ser buscadas via Cypher ou Variáveis Secretas
    password   = var.vcenter_password 
  }
}
```

## Guia de Migração de Estado (Legacy para HPE)

Se você já possui infraestrutura gerenciada pelo provedor `gomorpheus/morpheus`, siga este processo para migrar o estado sem destruir recursos:

1. **Backup do State**: `terraform state pull > backup.tfstate`.
2. **Edição do Código**: Renomeie os recursos de `morpheus_...` para `hpe_morpheus_...`.
3. **Migração de State**: Use o comando `terraform state mv`:
   ```bash
   terraform state mv morpheus_environment.demo hpe_morpheus_environment.demo
   ```
4. **Init**: Execute `terraform init` para baixar o novo provedor.

## Limitações Conhecidas
- O provedor HPE ainda está consolidando alguns recursos secundários da API do Morpheus. Consulte o changelog oficial para atualizações de paridade.
- Ambientes com proxys corporativos exigem a configuração de `HTTPS_PROXY` para que o provedor consiga baixar plugins e atingir a API do Morpheus.
