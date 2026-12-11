# 1. Terraform creates the key pair
resource "tls_private_key" "builder" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# 2. The private half is saved on my computer, readable only by me (0600)
resource "local_file" "builder_key" {
  content         = tls_private_key.builder.private_key_pem
  filename        = pathexpand(var.key_path)
  file_permission = "0600"
}

# 3. The public half is uploaded to AWS and put on the server
resource "aws_key_pair" "builder" {
  key_name   = "${var.name}-key"
  public_key = tls_private_key.builder.public_key_openssh
}
