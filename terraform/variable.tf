variable "region" {
  type = string
}

variable "profile" {
  type = string
}

variable "project" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "subnets" {
  type = list(object({
    name = string
    cidr_block = string
    public = bool
  }))
}


variable "key_name" {
  type = string
}

variable "rds" {
  description = "RDS configuration"
  type = object({
    identifier_suffix          = string
    engine                    = string
    engine_version            = string
    instance_class            = string
    allocated_storage         = number
    db_name                   = string
    master_username           = string
    publicly_accessible       = bool
    skip_final_snapshot       = bool
  })
}