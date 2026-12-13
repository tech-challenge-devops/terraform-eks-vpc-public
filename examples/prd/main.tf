provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../../"

  project_name       = "cloud-native"
  environment        = "prd"
  cluster_name       = "cloud-native-eks-prd"
  vpc_cidr           = "10.2.0.0/16"
  az_count           = 3
  single_nat_gateway = false

  # Produção: tráfego do ECR, SQS e STS fica dentro da AWS e os Flow Logs
  # registram as conexões recusadas.
  interface_endpoints = ["ecr.api", "ecr.dkr", "sqs", "sts"]
  enable_flow_logs    = true

  tags = {
    Environment = "prd"
  }
}
