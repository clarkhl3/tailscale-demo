resource "tailscale_acl" "policy" {
    acl = file("${path.module}/policy.hujson")
    overwrite_existing_content = true
}

resource "tailscale_tailnet_key" "api" {
    ephemeral = true
    preauthorized = true
    reusable = false
    expiry = 3600
    description = "Terraform API Server"
    tags = ["tag:API-Server"]

    depends_on = [tailscale_acl.policy]
}

resource "tailscale_tailnet_key" "web" {
    ephemeral = true
    preauthorized = true
    reusable = false
    expiry = 3600
    description = "Terraform Web Server"
    tags = ["tag:Web-Server"]

    depends_on = [tailscale_acl.policy]
}