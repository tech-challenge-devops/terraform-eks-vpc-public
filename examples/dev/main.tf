provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../../"

  project_name       = "cloud-native"
  environment        = "dev"
  cluster_name       = "cloud-native-eks-dev"
  vpc_cidr           = "10.0.0.0/16"
  az_count           = 2
  single_nat_gateway = true

  tags = {
    Environment = "dev"
  }
}
