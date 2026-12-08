terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }

  # Remote state in S3 (taught in class): the state is not on one laptop and not in Git.
  backend "s3" {
    bucket  = "jb-terraform-amir-toledano"
    key     = "terraform-builder/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true

    # State locking: while one apply/plan runs, Terraform writes a small
    # .tflock file next to the state in the same bucket. A second run sees
    # the lock and stops instead of overwriting the state. (Before Terraform
    # 1.10 this needed a separate DynamoDB table; now the bucket does it.)
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region
}
