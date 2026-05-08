#Enable rotation for the automatically created secret

resource "aws_secretsmanager_secret_rotation" "rds_rotation" {
  depends_on = [ aws_db_instance.rds_instance ]
  secret_id = aws_db_instance.rds_instance.master_user_secret[0].secret_arn

  rotation_rules {
    automatically_after_days = 30
  }
}

# • AWS creates the secret automatically when manage_master_user_password = true
# • The secret is stored in AWS Secrets Manager
# • Password is rotated automatically every 30 days
# • Rotation is handled by AWS (no Lambda needed for RDS managed users)
# • Terraform never stores or shows the password
# • Applications must always read credentials from Secrets Manager
# • Recommended production setup for RDS credentials