# terraform-eks-vpc

Módulo Terraform reutilizável para provisionar a rede base de um cluster
Amazon EKS: VPC, Internet Gateway, subnets públicas/privadas multi-AZ e
NAT Gateway(s).

## Recursos criados

- `aws_vpc` com DNS support/hostnames habilitados.
- `aws_internet_gateway`.
- Subnets públicas e privadas distribuídas em no mínimo 2 Availability Zones.
- Um Elastic IP + NAT Gateway por AZ (padrão) ou um único NAT Gateway
  compartilhado, conforme `single_nat_gateway`.
- Route tables públicas e privadas (uma privada por AZ).
- Tags obrigatórias para integração com o Kubernetes cloud provider:
  - `kubernetes.io/role/elb` nas subnets públicas
  - `kubernetes.io/role/internal-elb` nas subnets privadas
  - `kubernetes.io/cluster/<cluster_name>` na VPC e nas subnets
- VPC Gateway Endpoints de **S3** e **DynamoDB** (padrão, sem custo): as
  camadas das imagens do ECR e as gravações do analytics-service não passam
  pelo NAT Gateway.
- VPC Interface Endpoints opcionais (`ecr.api`, `ecr.dkr`, `sqs`, `sts`,
  `logs`...) nas subnets privadas, com um Security Group que libera 443 da VPC.
- VPC Flow Logs opcionais no CloudWatch Logs.
- Security Group padrão da VPC sem regras.

## Uso

```hcl
module "vpc" {
  source = "git::https://github.com/tech-challenge-devops/terraform-eks-vpc-public.git?ref=v1.0.0"

  project_name       = "cloud-native"
  environment        = "dev"
  cluster_name       = "cloud-native-eks"
  vpc_cidr           = "10.0.0.0/16"
  az_count           = 2
  single_nat_gateway = false

  tags = {
    Project = "cloud-native"
  }
}
```

## Variáveis

| Nome | Descrição | Padrão |
|---|---|---|
| `project_name` | Prefixo dos recursos | — |
| `environment` | Nome do ambiente | — |
| `cluster_name` | Nome do cluster EKS (usado nas tags) | — |
| `vpc_cidr` | CIDR block da VPC | — |
| `az_count` | Quantidade de AZs (mínimo 2) | `2` |
| `single_nat_gateway` | NAT único vs. um por AZ | `false` |
| `manage_default_security_group` | Esvazia o SG padrão da VPC | `true` |
| `gateway_endpoints` | Gateway Endpoints (`s3`, `dynamodb`) | `["s3", "dynamodb"]` |
| `interface_endpoints` | Interface Endpoints | `[]` |
| `enable_flow_logs` | Liga os Flow Logs | `false` |
| `flow_logs_traffic_type` | `ACCEPT`, `REJECT` ou `ALL` | `REJECT` |
| `flow_logs_retention_days` | Retenção do log group | `30` |
| `tags` | Tags adicionais | `{}` |

## Outputs

- `vpc_id`, `vpc_cidr`
- `public_subnet_ids`, `private_subnet_ids`
- `availability_zones`
- `nat_gateway_ids`, `nat_public_ips`
- `internet_gateway_id`, `public_route_table_id`, `private_route_table_ids`
- `public_subnet_cidrs`, `private_subnet_cidrs`
- `vpc_endpoint_ids`, `flow_logs_log_group`

## Compatibilidade

A versão 1.1.0 só acrescenta recursos e variáveis com padrão. Ao atualizar de
1.0.x, o `plan` mostra os novos Gateway Endpoints e o SG padrão sem regras;
nada existente é recriado. Para manter o comportamento antigo:
`gateway_endpoints = []` e `manage_default_security_group = false`.

## Exemplos por ambiente

`examples/dev`, `examples/hml` e `examples/prd` instanciam este módulo com
valores típicos de cada estágio (CIDR, quantidade de AZs, NAT único vs. por
AZ). Servem tanto de referência de uso quanto de alvo de validação no CI —
não são aplicados automaticamente.

## CI (GitHub Actions)

`.github/workflows/terraform-ci.yml` roda em PRs e pushes para `main`:

- `terraform fmt -check -recursive`
- `terraform init -backend=false` + `terraform validate` no módulo raiz e em
  cada `examples/<env>`
- `tflint`
- `checkov` (scan de segurança, `soft_fail: true` por enquanto)

## Versionamento

Este repositório segue tags semânticas (`v1.0.0`, `v1.1.0`, ...). Consumidores
devem sempre fixar um `ref` na URL do `source` para evitar quebras inesperadas.

## Tags e custos

Todo recurso que aceita tag recebe, além das tags de `var.tags`:

| Tag | Valor neste módulo |
| --- | --- |
| `Module` | `terraform-eks-vpc` (de qual repositório o recurso vem) |
| `Component` | `network` (agrupa o custo por tipo de componente) |
| `Name` | `<project>-<env>-vpc`, `-igw`, `-public-<az>`, `-private-<az>`, `-nat-<n>`, `-flow-logs` |

`Project`, `Environment`, `Application` e `CostCenter` vêm de `var.tags`:
o `terraform-eks-infra` passa as mesmas tags a todos os módulos. No Cost
Explorer, ative essas tags em *Billing → Cost allocation tags* e filtre ou
agrupe por elas (as tags demoram até 24 horas para aparecer).
