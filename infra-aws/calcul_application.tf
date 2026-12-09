# Calcul et application : poste client de test et serveur web de demonstration 

# Récupération automatique de la dernière image officielle Ubuntu 24.04 LTS dans eu-north-1
data "aws_ami" "ubuntu_2404" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (éditeur officiel Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Instance EC2 représentant le serveur applicatif de la PME
resource "aws_instance" "pme_server" {
  ami                    = data.aws_ami.ubuntu_2404.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.minisoc_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_pme_profile.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required" # Impose IMDSv2 (bonne pratique sécurité contre SSRF)
  }

  tags = {
    Name    = "minisoc-pme-app-server"
    Role    = "Serveur-PME"
    Project = "mini-soc-cloud-ia"
  }
}