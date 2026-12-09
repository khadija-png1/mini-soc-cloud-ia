# Identite et test : utilisateur ou role IAM dedie aux scenarios de test controles 

# Utilisateur IAM simulant un employé de la PME (activité normale + cible de tests SOC)
resource "aws_iam_user" "employe_test" {
  name = "employe-pme-test"

  tags = {
    Name    = "employe-pme-test"
    Role    = "Simulation-PME"
    Project = "mini-soc-cloud-ia"
  }
}

# Politique minimale accordée à l'employé de test (lecture S3 uniquement)
resource "aws_iam_user_policy" "employe_test_policy" {
  name = "employe-pme-lecture-limitee"
  user = aws_iam_user.employe_test.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "LectureBucketsAutorisee"
        Effect   = "Allow"
        Action   = [
          "s3:ListAllMyBuckets",
          "s3:GetBucketLocation"
        ]
        Resource = "*"
      }
    ]
  })
}

# Rôle IAM destiné au futur serveur EC2 de la PME (calcul_application.tf)
resource "aws_iam_role" "ec2_pme_role" {
  name = "minisoc-pme-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name    = "minisoc-pme-ec2-role"
    Project = "mini-soc-cloud-ia"
  }
}

# Profil d'instance permettant d'attacher le rôle IAM à une machine EC2
resource "aws_iam_instance_profile" "ec2_pme_profile" {
  name = "minisoc-pme-ec2-profile"
  role = aws_iam_role.ec2_pme_role.name
}