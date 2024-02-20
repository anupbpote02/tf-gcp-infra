
# Single VPC in the same state file logic

# variable "credentials_file" {
#   description = "Path to the GCP credentials file"
# }

# variable "project_id" {
#   description = "Google Cloud project ID"
#   type        = string
# }

# variable "region" {
#   description = "Google Cloud region"
#   type        = string
# }

# variable "vpc_name" {
#   description = "Name of the VPC"
#   type        = string
# }

# variable "webapp_subnet_name" {
#   description = "Name of the webapp subnet"
#   type        = string
# }

# variable "db_subnet_name" {
#   description = "Name of the db subnet"
#   type        = string
# }

# variable "webapp_subnet_cidr" {
#   description = "CIDR range for webapp subnet"
#   type        = string
# }

# variable "db_subnet_cidr" {
#   description = "CIDR range for db subnet"
#   type        = string
# }


# Multiple VPC's in the same state file logic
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

variable "routing_mode" {
  description = "Routing mode for the VPC"
  type        = string
  default     = "REGIONAL"  
}




variable "vpcs" {
  description = "Map of VPC configurations"
  type        = map(object({
    project_id            = string
    vpc_name              = string
    webapp_subnet_name    = string
    webapp_subnet_cidr    = string
    db_subnet_name        = string
    db_subnet_cidr        = string
    network_default_name  = string
  }))

}


# variable "vpcs" {
#   description = "Map of VPC configurations"
#   type        = map(object({
#     project_id            = string
#     vpc_name              = string
#     webapp_subnet_name    = string
#     webapp_subnet_cidr    = string
#     db_subnet_name        = string
#     db_subnet_cidr        = string
#   }))
#   default     = {}
# }


