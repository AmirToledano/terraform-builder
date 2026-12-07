# terraform-builder - the "builder" EC2 server on AWS

Terraform repo of the course final project. It creates one EC2 server named
`builder`, installs Docker + Docker Compose on it **automatically**, runs the
project's app on it, and **checks that it works before `terraform apply` finishes**.

| Repo | What's in it |
|---|---|
| [docker-pj](https://github.com/AmirToledano/docker-pj) | App, Dockerfile, Jenkinsfile, Helm chart |
| [gitops](https://github.com/AmirToledano/gitops) | Rendered manifests + ArgoCD ApplicationSet |
| **terraform-builder** (this repo) | The builder EC2 server |

## What it creates

| Resource | Details |
|---|---|
| EC2 `builder` | Ubuntu 24.04 (latest AMI from AWS SSM), `t3.micro`, default VPC, public subnet in `us-east-1a`, public IP, IMDSv2 only |
| SSH key | `tls_private_key` (RSA 4096) -> private key saved locally with `0600` (`local_file`) -> public key uploaded as `aws_key_pair` `builder-key` |
| Security Group | Inbound **22** (SSH) and **8080** (app) **only from my public IP** (detected automatically); all outbound allowed |
| Docker + app | `user_data` installs Docker + Compose and starts `amirtoledano/docker-pj:latest` with Docker Compose on port 8080 |
| Check | `remote-exec` waits for cloud-init, runs `docker --version`, `docker compose version` and `curl /health`. If any check fails, `apply` fails |
| State | Remote state in S3 bucket `jb-terraform-amir-toledano` (encrypted) |

## Files

```
versions.tf          Terraform + providers (aws, tls, local, http) + S3 backend
variables.tf         Region, AZ, instance type, image, app port, allowed CIDR, key path
network.tf           Default VPC + subnet, my public IP, Ubuntu AMI (no hard-coded ids)
ssh_key.tf           tls_private_key -> local_file (0600) -> aws_key_pair
security_group.tf    22 + app port from my IP only, all egress
ec2.tf               The builder instance, user_data, remote-exec checks
user_data.sh.tftpl   First-boot script: Docker, Compose, the app
outputs.tf           Public IP, app URL, SSH command, key path (sensitive), key name, SG id
```

## Run it

Prerequisites: Terraform >= 1.5, AWS credentials for `us-east-1` (`aws configure`).

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply          # ~3-5 minutes, ends with the remote-exec checks
terraform output app_url # open it in the browser
```

Connect to the server:

```bash
$(terraform output -raw ssh_command)
```

Clean up (stops the AWS charges):

```bash
terraform destroy
```

## Design choices

- **Everything automatic:** no manual SSH install. `user_data` installs, `remote-exec`
  verifies, so "the script runs successfully before Terraform completes".
- **user_data vs remote-exec:** `user_data` runs by itself at first boot (cloud-init),
  Terraform does not wait for it. `remote-exec` runs over SSH from Terraform, so
  Terraform waits and fails if a check fails. Together: install + verify.
- **Only my IP:** SSH and the app are not open to the whole internet (`0.0.0.0/0`).
- **No hard-coded ids:** default VPC, subnet and AMI are looked up with data sources,
  so the code works in any account.
- **The private key** is written in the WSL home folder (`~/.ssh/builder_key.pem`),
  where `0600` permissions really apply (on `/mnt/c` they don't, and `ssh` refuses the key).
  `*.pem` and state files are in `.gitignore`.
- **Known trade-off:** `tls_private_key` keeps the private key in the Terraform state.
  That is why the state is in a private, encrypted S3 bucket and never in Git.
