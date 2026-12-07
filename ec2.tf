resource "aws_instance" "builder" {
  ami                         = data.aws_ssm_parameter.ubuntu.value
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.public.ids[0]
  vpc_security_group_ids      = [aws_security_group.builder.id]
  key_name                    = aws_key_pair.builder.key_name
  associate_public_ip_address = true

  # Runs once on first boot: installs Docker + Compose and starts the app
  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_image = var.app_image
    app_port  = var.app_port
  })
  user_data_replace_on_change = true

  # IMDSv2 only (security best practice)
  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "builder"
  }

  # Terraform connects over SSH and checks that everything really works.
  # If a check fails, "terraform apply" fails - no silent half-built server.
  connection {
    type        = "ssh"
    user        = "ubuntu"
    host        = self.public_ip
    private_key = tls_private_key.builder.private_key_pem
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "cloud-init status --wait > /dev/null || true",
      "sudo docker --version",
      "sudo docker compose version",
      "for i in $(seq 1 30); do curl -sf http://localhost:${var.app_port}/health && exit 0; sleep 5; done; echo 'app did not start'; exit 1",
    ]
  }
}
