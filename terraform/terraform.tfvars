region   = "ap-south-1"
profile  = "tf-user"

vpc_cidr = "10.0.0.0/16"
key_name = "ssh-key"
subnets = [
  {
    name       = "public-subnet1"
    cidr_block = "10.0.1.0/24"
    public     = true
  },
  {
    name       = "public-subnet2"
    cidr_block = "10.0.2.0/24"
    public     = true
  },
  {
    name       = "private-subnet1"
    cidr_block = "10.0.3.0/24"
    public     = false
  },
  {
    name       = "private-subnet2"
    cidr_block = "10.0.4.0/24"
    public     = false
  }
]

project = "myproject"

rds = {
  identifier_suffix          = "rds-instance"
  engine                    = "mysql"
  engine_version            = "8.0"
  instance_class            = "db.t3.micro"
  allocated_storage         = 20
  db_name                   = "testdb"
  master_username           = "admin"
  publicly_accessible       = false
  skip_final_snapshot       = true
}