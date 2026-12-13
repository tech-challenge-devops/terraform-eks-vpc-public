variable "project_name" {
  description = "Nome do projeto, usado como prefixo dos recursos"
  type        = string
}

variable "environment" {
  description = "Nome do ambiente (dev, staging, prod)"
  type        = string
}

variable "cluster_name" {
  description = "Nome do cluster EKS, usado nas tags kubernetes.io/cluster/<name> exigidas pelo cloud provider"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block da VPC"
  type        = string
}

variable "az_count" {
  description = "Quantidade de Availability Zones a utilizar (mínimo 2)"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2
    error_message = "É necessário utilizar no mínimo 2 Availability Zones."
  }
}

variable "single_nat_gateway" {
  description = "Se true, cria um único NAT Gateway compartilhado (menor custo, menor resiliência). Se false, cria um NAT Gateway por AZ (alta disponibilidade)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags adicionais aplicadas a todos os recursos do módulo"
  type        = map(string)
  default     = {}
}

variable "manage_default_security_group" {
  description = "Remove todas as regras do Security Group padrão da VPC (nenhum recurso do projeto o usa)"
  type        = bool
  default     = true
}

variable "gateway_endpoints" {
  description = "VPC Gateway Endpoints (sem custo). Valores aceitos: s3, dynamodb."
  type        = list(string)
  default     = ["s3", "dynamodb"]

  validation {
    condition     = alltrue([for e in var.gateway_endpoints : contains(["s3", "dynamodb"], e)])
    error_message = "Gateway endpoints só existem para s3 e dynamodb."
  }
}

variable "interface_endpoints" {
  description = "VPC Interface Endpoints nas subnets privadas (cobram por hora e AZ). Ex.: [\"ecr.api\", \"ecr.dkr\", \"sqs\", \"sts\", \"logs\"]."
  type        = list(string)
  default     = []
}

variable "enable_flow_logs" {
  description = "Liga os VPC Flow Logs no CloudWatch Logs"
  type        = bool
  default     = false
}

variable "flow_logs_traffic_type" {
  description = "Tráfego registrado nos Flow Logs: ACCEPT, REJECT ou ALL"
  type        = string
  default     = "REJECT"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.flow_logs_traffic_type)
    error_message = "Use ACCEPT, REJECT ou ALL."
  }
}

variable "flow_logs_retention_days" {
  description = "Dias de retenção do log group dos Flow Logs"
  type        = number
  default     = 30
}
