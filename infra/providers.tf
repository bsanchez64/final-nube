terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Proyecto = var.proyecto
    }
  }
}

data "aws_caller_identity" "actual" {}

data "aws_availability_zones" "disponibles" {
  state = "available"
}
