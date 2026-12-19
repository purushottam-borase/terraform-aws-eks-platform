
terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
  # Remote state with locking. Bootstrap note: the S3 bucket and DynamoDB
  # table must exist before `terraform init` (create them once, by hand or
  # with a tiny bootstrap stack) — Terraform cannot create its own backend.
  backend "s3" {
    bucket         = "devopsparth-tfstate"
    key            = "eks-platform/dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "tf-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source = "../../modules/vpc"
  name   = "platform-dev"
  cidr   = "10.0.0.0/16"
  azs    = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

module "eks" {
  source       = "../../modules/eks"
  cluster_name = "platform-dev"
  subnet_ids   = module.vpc.private_subnet_ids
}

output "cluster_name" {
  value = module.eks.cluster_name
}
