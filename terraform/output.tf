# Output RDS endpoint
output "rds_endpoint" {
  value = aws_db_instance.rds_instance.endpoint
}

# Output RDS address (hostname only)
output "rds_address" {
  value = aws_db_instance.rds_instance.address
}

# Output RDS port
output "rds_port" {
  value = aws_db_instance.rds_instance.port
}

# Output Secrets Manager secret ARN
output "rds_master_secret_arn" {
  value = aws_db_instance.rds_instance.master_user_secret[0].secret_arn
}

# Output Secrets Manager secret name
output "rds_master_secret_name" {
  value = aws_db_instance.rds_instance.master_user_secret[0].secret_arn
}

# Notes:
# • master_user_secret is available only when manage_master_user_password = true
# • Outputs are populated after RDS creation
# • Secret contains username and password JSON
# • Use secret ARN/name in applications or IAM policies