output "aws_region" {
  description = "Région AWS où l'infrastructure Mini-SOC est déployée"
  value       = var.aws_region
}

output "vpc_id" {
  description = "Identifiant du VPC de la PME"
  value       = aws_vpc.minisoc_vpc.id
}

output "public_subnet_id" {
  description = "Identifiant du sous-réseau public"
  value       = aws_subnet.public_subnet.id
}

output "audit_bucket_name" {
  description = "Nom du bucket S3 recevant les logs CloudTrail"
  value       = aws_s3_bucket.audit_logs.id
}

output "cloudtrail_name" {
  description = "Nom de la piste d'audit CloudTrail"
  value       = aws_cloudtrail.minisoc_trail.name
}

output "employe_test_username" {
  description = "Nom de l'utilisateur IAM de test"
  value       = aws_iam_user.employe_test.name
}

output "ec2_instance_id" {
  description = "Identifiant de l'instance EC2 du serveur PME"
  value       = aws_instance.pme_server.id
}

output "ec2_public_ip" {
  description = "Adresse IP publique de l'instance EC2"
  value       = aws_instance.pme_server.public_ip
}