# Guia de Implantação — Execução via Morpheus Data

Este guia descreve como configurar a plataforma **Morpheus Data** para atuar como o orquestrador e executor dos planos Terraform definidos neste repositório, utilizando o provedor oficial da **HPE**.

## Pré-requisitos
- Acesso administrativo ao console do Morpheus.
- Binário do Terraform (v1.2.0+) instalado e configurado nas `Appliance Settings`.
- Conectividade da Appliance com o repositório Git.

---

## 1. Configuração do Repositório (Git)
Para que o Morpheus tenha acesso ao código:
1. Navegue até **Infrastructure -> Provisioning -> Code Repositories**.
2. Clique em **+ ADD**.
3. Preencha os detalhes:
   - **Name**: `loonar-terraform-hpe`
   - **URL**: URL deste repositório Git.
   - **Branch**: `main` (ou a branch de desenvolvimento).
   - **Credentials**: Selecione a credencial SSH ou Token Git configurada.

---

## 2. Criação do Spec Template (Terraform)
O Spec Template define como o Morpheus deve ler o código Terraform.
1. Vá para **Library -> Blueprints -> Spec Templates**.
2. Clique em **+ ADD**.
3. Configure os campos:
   - **Type**: `Terraform`
   - **Name**: `Azure VM with Nginx (HPE)`
   - **Source**: `Repository`
   - **Repository**: Selecione o repositório criado no passo anterior.
   - **File Path**: `./examples/guides/azure_nginx_vm.tf`
   - **Terraform Version**: `1.2.0` (ou superior).

---

## 3. Mapeamento de Variáveis e Segredos
O Morpheus pode injetar variáveis automaticamente no Terraform. Recomendamos o uso do **Cypher** para segurança.

### Configuração de Inputs
No Spec Template, você pode definir como as variáveis `morpheus_url`, `morpheus_username` e `morpheus_password` serão preenchidas:

| Variável Terraform | Origem sugerida no Morpheus |
|---|---|
| `morpheus_url` | `${morpheus.applianceUrl}` |
| `morpheus_username` | `${cypher.read('secret/morpheus/user')}` |
| `morpheus_password` | `${cypher.read('secret/morpheus/pass')}` |

> [!TIP]
> Você pode criar **Option Types** para permitir que o usuário escolha o nome da VM ou o tamanho do plano (Standard_B1s, etc.) durante o provisionamento.

---

## 4. Publicação no Catálogo (App Blueprint)
Para permitir o provisionamento self-service:
1. Vá para **Library -> Blueprints -> App Blueprints**.
2. Clique em **+ ADD**.
3. Selecione o tipo **Terraform**.
4. Associe o **Spec Template** criado no passo 2.
5. Em **Service Catalog**, marque "Expose as Service" para que apareça para os usuários finais.

---

## Solução de Problemas Comuns

### Erro: "Terraform binary not found"
- **Causa**: O caminho do Terraform não está configurado nas configurações globais da Appliance.
- **Solução**: Vá em `Administration -> Settings -> Appliance` e valide o caminho em `Terraform Binary Path`.

### Erro: "Authentication failed"
- **Causa**: As credenciais do Git ou as chaves injetadas via Cypher estão incorretas.
- **Solução**: Valide o acesso do Morpheus ao repositório e teste a leitura das chaves Cypher via CLI do Morpheus.

---

## Referências
- [Morpheus Data Documentation - Terraform Integration](https://docs.morpheusdata.com/en/latest/integration_guides/infrastructure/terraform.html)
- [HPE Terraform Provider Registry](https://registry.terraform.io/providers/HPE/hpe/latest/docs)

---
**Disclaimer**: Certifique-se de que os Grupos e Nuvens referenciados nos Data Sources do Terraform estão visíveis para o usuário que executará o Blueprint.
