terraform {
    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = "~> 6.61"
        }
        tailscale = {
            source  = "tailscale/tailscale"
            version = "~> 0.17"
        }
    }
    required_version = ">= 1.15"
}

provider "aws" {
    region = var.aws_region
}

provider "tailscale" {
    tailnet = var.tailnet
    oauth_client_id     = var.tailscale_oauth_client_id
    oauth_client_secret = var.tailscale_oauth_client_secret
    scopes = ["policy_file", "auth_keys"]
}