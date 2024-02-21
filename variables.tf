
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

variable "zone" {
  description = "Google Cloud zone"
  type        = string
}


variable "routing_mode" {
  description = "Routing mode for the VPC"
  type        = string
  default     = "REGIONAL"  
}

variable "machine_type" {
  description = "Machine type for the GCE instance"
  type        = string
  default     = "e2-medium"
}

variable "boot_disk_image" {
  description = "Image for the boot disk of the GCE instance"
  type        = string
  default     = "webapp-image"
}

variable "boot_disk_type" {
  description = "Type of the boot disk for the GCE instance"
  type        = string
  default     = "pd-balanced"
}

variable "boot_disk_size" {
  description = "Size of the boot disk for the GCE instance (in GB)"
  type        = number
  default     = 100
}

variable "route_dest_range" {
  description = "Destination IP range for the default route"
  type        = string
  default     = "0.0.0.0/0"
}

variable "route_next_hop_gateway" {
  description = "Next hop gateway for the default route"
  type        = string
  default     = "default-internet-gateway"
}

variable "webapp_firewall_ports" {
  description = "List of ports for the web application firewall rule"
  type        = list(string)
  default     = ["3000"]
}

variable "ssh_firewall_ports" {
  description = "List of ports for the SSH firewall rule"
  type        = list(string)
  default     = ["22"]
}


variable "instance_tags" {
  description = "List of tags for the Google Compute Engine instance"
  type        = list(string)
  default     = ["csye6225"]
}

variable "webapp_firewall_protocols" {
  description = "List of protocols for the web application firewall rule"
  type        = list(string)
  default     = ["tcp"]
}

variable "webapp_firewall_source_ranges" {
  description = "List of source IP ranges for the web application firewall rule"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_firewall_protocols" {
  description = "List of protocols for the SSH firewall rule"
  type        = list(string)
  default     = ["tcp"]
}

variable "ssh_firewall_source_ranges" {
  description = "List of source IP ranges for the SSH firewall rule"
  type        = list(string)
  default     = ["0.0.0.0/0"]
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
    instance_name_prefix  = string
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


