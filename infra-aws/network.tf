data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "minisoc_vpc" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "minisoc-pme-vpc"
    Project = "mini-soc-cloud-ia"
  }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.minisoc_vpc.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name    = "minisoc-pme-public-subnet"
    Project = "mini-soc-cloud-ia"
  }
}

resource "aws_internet_gateway" "minisoc_igw" {
  vpc_id = aws_vpc.minisoc_vpc.id

  tags = {
    Name    = "minisoc-pme-igw"
    Project = "mini-soc-cloud-ia"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.minisoc_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.minisoc_igw.id
  }

  tags = {
    Name    = "minisoc-pme-public-rt"
    Project = "mini-soc-cloud-ia"
  }
}

resource "aws_route_table_association" "public_rta" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "minisoc_sg" {
  name        = "minisoc-pme-sg"
  description = "Security group de base pour les ressources du Mini-SOC PME"
  vpc_id      = aws_vpc.minisoc_vpc.id

  egress {
    description = "Autoriser tout le trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "minisoc-pme-sg"
    Project = "mini-soc-cloud-ia"
  }
}