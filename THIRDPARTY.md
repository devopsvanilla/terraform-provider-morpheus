# Soluções de Terceiros — Integração HPE Morpheus

Este arquivo lista todas as dependências e soluções de terceiros utilizadas para o funcionamento do provedor Terraform HPE para Morpheus.

| Nome da Solução | Licença | Versão (Estimada/Base) | Link Oficial | Descrição |
|---|---|---|---|---|
| **HPE Terraform Provider** | Apache 2.0 | >= 1.2.0 | [HPE Provider](https://github.com/HPE/terraform-provider-hpe) | Provedor oficial da HPE para automação de infraestrutura, incluindo Morpheus. |
| **Morpheus Go SDK** | Apache 2.0 | ~ 0.6.0 | [Morpheus Go SDK](https://github.com/gomorpheus/morpheus-go-sdk) | SDK em Go utilizado internamente para comunicação com a API do Morpheus. |
| **Terraform Plugin SDK v2** | MPL 2.0 | >= 2.30.0 | [Terraform SDK](https://github.com/hashicorp/terraform-plugin-sdk) | Framework base para desenvolvimento de provedores Terraform. |
| **Go Resty** | MIT | >= 2.10.0 | [Go Resty](https://github.com/go-resty/resty) | Biblioteca HTTP client para Go, usada para chamadas REST robustas. |
| **Terraform CLI** | MPL 2.0 | >= 1.2.0 | [Terraform](https://www.terraform.io/) | Motor de orquestração de infraestrutura como código. |
| **Mermaid.js** | MIT | N/A | [Mermaid](https://mermaid.js.org/) | Utilizado para renderização de diagramas técnicos na documentação. |

---

### Notas Adicionais
- As versões exatas podem variar conforme o release mais recente do provedor HPE no Terraform Registry.
- A migração do provedor legacy para o HPE não altera as dependências de rede (HTTPS/API), apenas a estrutura de chamadas do cliente HCL.
