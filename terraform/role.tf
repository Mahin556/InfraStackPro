resource "aws_iam_role" "ec2_role" {
  depends_on = [ aws_db_instance.rds_instance ]
  name = "ec2-rds-access-role"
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

}

resource "aws_iam_policy" "ec2_secrets_policy" {
  depends_on = [ aws_db_instance.rds_instance ]
  name = "ec2-secretsmanager-read"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = aws_db_instance.rds_instance.master_user_secret[0].secret_arn
      }
    ]
  })
}

resource "aws_iam_policy" "ec2_ssm_policy" {
  depends_on = [ aws_db_instance.rds_instance ]
  name = "ec2-ssm-parameter-read"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = "arn:aws:ssm:${var.region}:${data.aws_caller_identity.current.account_id}:parameter/prod/flaskapp/db/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_secrets_policy" {
  depends_on = [ aws_db_instance.rds_instance ]
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_secrets_policy.arn
}

resource "aws_iam_role_policy_attachment" "attach_ssm_policy" {
  depends_on = [ aws_db_instance.rds_instance ]
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_ssm_policy.arn
}

# ----------------------------------------
# Instance profile
# ----------------------------------------
resource "aws_iam_instance_profile" "ec2_profile" {
  depends_on = [ aws_db_instance.rds_instance ]
  name = "ec2-rds-access-profile"
  role = aws_iam_role.ec2_role.name
}

# • EC2 can read RDS credentials from Secrets Manager
# • EC2 can read RDS endpoint/port/user from SSM Parameter Store
# • No secrets stored on the instance
# • Follows least-privilege principle
# • For SecureString SSM parameters, also allow:
#   kms:Decrypt on the parameter KMS key