output "api_publish_url" {
  value = "https://${local.api_hostname}.${var.tailnet_dns_suffix}/publish"
}

output "web_url" {
  value = "https://${local.web_hostname}.${var.tailnet_dns_suffix}/"
}


output "instance_ids" {
  value = {
    api = aws_instance.api.id
    web = aws_instance.web.id
  }
}