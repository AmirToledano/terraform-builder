variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "AZ for the server (us-east-1a supports t3 instances)"
  type        = string
  default     = "us-east-1a"
}

variable "instance_type" {
  description = "EC2 size: t3.micro is enough for Docker + the app"
  type        = string
  default     = "t3.micro"
}

variable "app_image" {
  description = "Docker image the server runs (built and pushed by Jenkins)"
  type        = string
  default     = "amirtoledano/docker-pj:latest"
}

variable "app_port" {
  description = "Port of the app, opened in the Security Group"
  type        = number
  default     = 5001
}

variable "allowed_cidr" {
  description = "Who may reach SSH and the app. Empty = only my current public IP (detected automatically)"
  type        = string
  default     = ""
}

variable "key_path" {
  description = "Where the private SSH key is saved (inside WSL, so 0600 permissions really apply)"
  type        = string
  default     = "~/.ssh/builder_key.pem"
}

variable "name" {
  description = "Name of the server and its resources (change it to run a second copy)"
  type        = string
  default     = "builder"
}