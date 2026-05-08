# --------------------------------------------------
# SSM Parameters
# --------------------------------------------------

resource "aws_ssm_parameter" "rds_endpoint" {
  name  = "/prod/flaskapp/db/host_name"
  type  = "String"
  value = aws_db_instance.rds_instance.address
}

resource "aws_ssm_parameter" "rds_port" {
  name  = "/prod/flaskapp/db/port"
  type  = "String"
  value = aws_db_instance.rds_instance.port
}

resource "aws_ssm_parameter" "rds_db_name" {
  name  = "/prod/flaskapp/db/db_name"
  type  = "String"
  value = aws_db_instance.rds_instance.db_name
}

resource "aws_ssm_parameter" "rds_username" {
  name  = "/prod/flaskapp/db/user_name"
  type  = "String"
  value = aws_db_instance.rds_instance.username
}

resource "aws_ssm_parameter" "secret_name" {
  name  = "/prod/flaskapp/db/secret_arn"
  type  = "String"
  value = aws_db_instance.rds_instance.master_user_secret[0].secret_arn
}

# • Do NOT store DB password in Parameter Store
# • Password must stay in Secrets Manager
# • Parameter Store is ideal for non-sensitive metadata
# • Use SecureString only if absolutely required
# • EC2/EKS needs ssm:GetParameter permission
# • Naming convention with paths is best practice