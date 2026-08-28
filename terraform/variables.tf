variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "tailnet" {
  type        = string
  description = "Tailnet name from the admin console."
}

variable "tailnet_dns_suffix" {
  type        = string
  description = "MagicDNS suffix"
}

variable "tailscale_oauth_client_id" {
  type      = string
  sensitive = true
}

variable "tailscale_oauth_client_secret" {
  type      = string
  sensitive = true
}