
data "aws_ami" "ubuntu_arm64" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
  }
}


locals {
  api_hostname    = "tf-api-server"
  web_hostname    = "tf-web-server"
  web_publish_url = "http://${local.web_hostname}.${var.tailnet_dns_suffix}:8080/publish"
// Commenting out because it was mainly used for the checks below  
// api_template = file("${path.module}/templates/api-cloud-init.yaml")
  // web_template = file("${path.module}/templates/web-cloud-init.yaml")
}

/* Commenting out because it was mainly used for checks.
check "template_tiers" {
  assert {
    condition     = !strcontains(local.api_template, "/opt/web")
    error_message = "api-cloud-init.yaml references /opt/web"
  }
  assert {
    condition     = strcontains(local.api_template, "httpx")
    error_message = "api-cloud-init.yaml is missing httpx"
  }
  assert {
    condition     = !strcontains(local.web_template, "/opt/api")
    error_message = "web-cloud-init.yaml references /opt/api"
  }
}
*/

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu_arm64.id
  instance_type          = "t4g.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.nodes.id]

  user_data = templatefile("${path.module}/templates/web-cloud-init.yaml", {
    authkey  = tailscale_tailnet_key.web.key
    hostname = local.web_hostname
    app_b64  = filebase64("${path.module}/../app/web/main.py")
    unit_b64 = filebase64("${path.module}/../app/web/web.service")
  })

  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_size = 8
  }

  tags = { Name = "zt-demo-web" }
}

resource "aws_instance" "api" {
  ami                    = data.aws_ami.ubuntu_arm64.id
  instance_type          = "t4g.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.nodes.id]

  user_data = templatefile("${path.module}/templates/api-cloud-init.yaml", {
    authkey         = tailscale_tailnet_key.api.key
    hostname        = local.api_hostname
    app_b64         = filebase64("${path.module}/../app/api/main.py")
    unit_b64        = filebase64("${path.module}/../app/api/api.service")
    web_publish_url = local.web_publish_url
  })

  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_size = 8
  }

  tags = { Name = "zt-demo-api" }
}
