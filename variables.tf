variable "credentials_file" {
  description = "Path to the GCP credentials file"
}

variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
}

variable "region" {
  description = "Google Cloud region"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "webapp_subnet_name" {
  description = "Name of the webapp subnet"
  type        = string
}

variable "db_subnet_name" {
  description = "Name of the db subnet"
  type        = string
}

variable "webapp_subnet_cidr" {
  description = "CIDR range for webapp subnet"
  type        = string
}

variable "db_subnet_cidr" {
  description = "CIDR range for db subnet"
  type        = string
}
