provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../../"

  project_name       = "cloud-native"
  environment        = "hml"
  cluster_name       = "cloud-native-eks-hml"
  vpc_cidr           = "10.1.0.0/16"
  az_count           = 2
  single_nat_gateway = false

  tags = {
    Environment = "hml"
  }
}
