# Integração Morpheus Data — Provedor Terraform HPE (Moderno)

Este documento descreve como integrar e utilizar o novo provedor oficial da **HPE** para gerenciar a plataforma **Morpheus Data** via Terraform.

## Objetivo
Padronizar e automatizar a gestão da infraestrutura na plataforma Morpheus utilizando o provedor oficial suportado pela HPE (`HPE/hpe`), garantindo longevidade e suporte a novas funcionalidades.

## Diagrama da Solução
```mermaid
graph TD
    A[Terraform CLI] -->|HPE Provider| B(HPE/hpe)
    B -->|API Requests| C[Morpheus CMP]
    C -->|Orquestração| D[Clouds: AWS, Azure, VMware, etc.]
    C -->|Self-Referencing| B
    C -->|Governança| E[Políticas e Grupos]
```

## Cenários de Integração
1. **IaC para Morpheus**: Uso do Terraform externo (CLI/CI-CD) para configurar a plataforma Morpheus.
2. **Morpheus como Executor**: Configuração do Morpheus para executar planos Terraform que provisionam recursos.

## Requisitos e Dependências
- **Terraform**: v1.2.0+
- **Morpheus**: Versão compatível com a API v2+
- **Credenciais**:
  - `MORPHEUS_URL`: URL base da instância.
  - `MORPHEUS_ACCESS_TOKEN` ou `MORPHEUS_USERNAME`/`MORPHEUS_PASSWORD`.

## Como Utilizar e Resultados Esperados

### 1. Declaração do Provedor
Crie um arquivo `providers.tf`:

```hcl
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
```

### 2. Exemplo de Recurso (Ambiente)
```hcl
resource "hpe_morpheus_environment" "prod" {
  name = "Produção"
  code = "prod"
}
```

### 3. Resultados Esperados
Ao executar `terraform apply`, o recurso deve aparecer imediatamente no console do Morpheus sob a seção correspondente.

## Integração como Executor (Morpheus Runtime)

Para que o Morpheus execute seus planos Terraform utilizando o provedor HPE, siga estas etapas de configuração na plataforma:

1. **Adicionar Repositório**: Em `Provisioning -> Code Repositories`, adicione o repositório Git que contém o código Terraform.
2. **Criar Spec Template**: Em `Library -> Blueprints -> Spec Templates`, crie um novo template do tipo `Terraform`.
3. **Configurar Runtime**: No Spec Template, selecione a versão do Terraform compatível (v1.2.0+) e aponte para o diretório de execução.
4. **Vincular Provider**: Certifique-se de que o `required_providers` no código aponta para `HPE/hpe`. O Morpheus baixará o plugin automaticamente durante o provisionamento.

## Tabela de Migração (Legacy -> HPE)

| Recurso Legado | Recurso HPE (Novo) |
|---|---|
| `morpheus_group` | `hpe_morpheus_group` |
| `morpheus_cloud` | `hpe_morpheus_cloud` |
| `morpheus_instance` | `hpe_morpheus_instance` |
| `morpheus_environment` | `hpe_morpheus_environment` |

## Guia de Solução de Problemas Comuns

### 1. Erro de Autenticação (401 Unauthorized)
- **Causa**: Token expirado ou credenciais incorretas.
- **Solução**: Verifique se o `access_token` tem as permissões necessárias e se a URL está correta.

### 2. Certificado SSL Inválido
- **Causa**: Uso de certificados self-signed sem configuração de confiança.
- **Solução**: Adicione `allow_unverified_tls = true` dentro do bloco `morpheus` para ambientes de teste.
- **Feature Parity**: As of V1.0.0 the [HPE](https://registry.terraform.io/providers/HPE/hpe/latest) provider achieved full feature parity with the Morpheus provider, ensuring a smooth transition for your infrastructure.
- **Migration Path**: We strongly encourage all users to begin migrating. Please refer to our [Migration Guide](https://registry.terraform.io/providers/HPE/hpe/latest/docs) for step-by-step instructions.

---

## Referências
- [Link para o Provedor HPE no Terraform Registry](https://registry.terraform.io/providers/HPE/hpe/latest/docs)
- [Repositório Oficial do Provedor HPE](https://github.com/HPE/terraform-provider-hpe)

## Artigos de Acreditação
- [Anúncio de Parceria HPE & Morpheus Data](https://www.hpe.com/us/en/newsroom/blog-post/2024/05/hpe-and-morpheus-data-partner-to-accelerate-hybrid-cloud.html)
- [HPE Morpheus Integration - Technical Benchmarks](https://developer.hpe.com/blog/morpheus-data-integration-with-hpe-oneview-and-greenlake/)

## Isenção de Responsabilidade
Este guia foi gerado para fins de instrução técnica. O uso deste provedor em ambientes produtivos deve seguir as políticas de mudança e segurança da sua organização. O provedor antigo `gomorpheus/morpheus` será descontinuado em 01/08/2026.

## Como Contribuir
- Siga o padrão de **Conventional Commits**.
- Branches devem seguir o padrão `feature/` ou `fix/`.
- Todo PR exige revisão de um SRE.
