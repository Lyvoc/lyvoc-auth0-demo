terraform {
  # Cross-variable validation (variables.tf) needs 1.9
  required_version = ">= 1.9"

  required_providers {
    auth0 = {
      source  = "auth0/auth0"
      version = "~> 1.60"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  # State in S3, one per workspace (customer): customers/<workspace>/terraform.tfstate.
  # Versioned and encrypted bucket, public access blocked: the state holds
  # the client secrets and the test password. Locked by a lock file next to
  # it (no DynamoDB table). Locally: AWS_PROFILE (aws sso login) with access
  # to the bucket; GitHub: the role of the workflow (README.md).
  backend "s3" {
    bucket               = "lyvoc-auth0-demo-tfstate-521436693723"
    region               = "eu-north-1"
    key                  = "terraform.tfstate"
    workspace_key_prefix = "customers"
    encrypt              = true
    use_lockfile         = true
  }
}

# Credentials of the Terraform M2M application, read from the environment:
# AUTH0_DOMAIN, AUTH0_CLIENT_ID, AUTH0_CLIENT_SECRET (see README.md)
provider "auth0" {}
