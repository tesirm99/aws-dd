terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.42.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
  access_key = var.aws_access_key_id
  secret_key = var.aws_secret_access_key
}