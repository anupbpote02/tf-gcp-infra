variable "credentials_file" {
  type        = string
  description = "Path to the GCP credentials file"
}

variable "project_id" {
  type        = string
  description = "Google Cloud project ID"
}

variable "region" {
  type        = string
  description = "Google Cloud region"
}

variable "zone" {
  type        = string
  description = "Google Cloud zone"
}

variable "routing_mode" {
  type        = string
  default     = "REGIONAL"
  description = "Routing mode for the VPC"
}

variable "machine_type" {
  type        = string
  default     = "e2-medium"
  description = "Machine type for the GCE instance"
}

variable "boot_disk_image" {
  type        = string
  default     = "webapp-image"
  description = "Image for the boot disk of the GCE instance"
}

variable "boot_disk_type" {
  type        = string
  default     = "pd-balanced"
  description = "Type of the boot disk for the GCE instance"
}

variable "boot_disk_size" {
  type        = number
  default     = 100
  description = "Size of the boot disk for the GCE instance (in GB)"
}

variable "route_dest_range" {
  type        = string
  default     = "0.0.0.0/0"
  description = "Destination IP range for the default route"
}

variable "route_next_hop_gateway" {
  type        = string
  default     = "default-internet-gateway"
  description = "Next hop gateway for the default route"
}

variable "webapp_firewall_ports" {
  type        = list(string)
  default     = ["3000"]
  description = "List of ports for the web application firewall rule"
}

variable "ssh_firewall_ports" {
  type        = list(string)
  default     = ["22"]
  description = "List of ports for the SSH firewall rule"
}

variable "webapp_firewall_name" {
  type        = string
  description = "Name for the web application firewall rule"
  default     = "http-web-custom"
}

variable "deny_ssh_firewall_name" {
  type        = string
  description = "Name for the deny SSH firewall rule"
  default     = "deny-ssh"
}
variable "instance_tags" {
  type        = list(string)
  default     = ["csye6225"]
  description = "List of tags for the Google Compute Engine instance"
}

variable "webapp_firewall_protocols" {
  type        = list(string)
  default     = ["tcp"]
  description = "List of protocols for the web application firewall rule"
}

variable "webapp_firewall_source_ranges" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "List of source IP ranges for the web application firewall rule"
}

variable "ssh_firewall_protocols" {
  type        = list(string)
  default     = ["tcp"]
  description = "List of protocols for the SSH firewall rule"
}

variable "ssh_firewall_source_ranges" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "List of source IP ranges for the SSH firewall rule"
}

variable "private_ip_address_name" {
  type        = string
  description = "Name for the internal global address"
  default     = "private-ip-address"
}

variable "private_ip_address_purpose" {
  type        = string
  description = "Purpose for the internal global address"
  default     = "VPC_PEERING"
}

variable "private_ip_address_type" {
  type        = string
  description = "Address type for the internal global address"
  default     = "INTERNAL"
}

variable "db_instance_region" {
  type        = string
  description = "Region for the Cloud SQL instance"
  default     = "us-east1"
}

variable "db_instance_database_version" {
  type        = string
  description = "Database version for the Cloud SQL instance"
  default     = "MYSQL_8_0"
}

variable "db_instance_tier" {
  type        = string
  description = "Tier for the Cloud SQL instance"
  default     = "db-n1-standard-1"
}

variable "db_instance_availability_type" {
  type        = string
  description = "Availability type for the Cloud SQL instance"
  default     = "REGIONAL"
}

variable "db_instance_disk_type" {
  type        = string
  description = "Disk type for the Cloud SQL instance"
  default     = "pd-ssd"
}

variable "db_instance_disk_size" {
  type        = number
  description = "Disk size for the Cloud SQL instance (in GB)"
  default     = 100
}

variable "webapp_database_name" {
  type        = string
  description = "Name for the CloudSQL Database"
  default     = "webapp"
}

variable "webapp_user_name" {
  type        = string
  description = "Name for the CloudSQL Database User"
  default     = "webapp"
}

# DNS and service account for log & mon

variable "logging_sa_account_id" {
  type        = string
  description = "Account ID for the logging service account"
}

variable "logging_sa_display_name" {
  type        = string
  description = "Display name for the logging service account"
}

variable "logging_sa_description" {
  type        = string
  description = "Description for the logging service account"
}

variable "logging_admin_role" {
  type        = string
  description = "Role for logging admin"
  default     = "roles/logging.admin"
}

variable "metric_writer_role" {
  type        = string
  description = "Role for monitoring metric writer"
  default     = "roles/monitoring.metricWriter"
}

variable "pubsub_role" {
  type        = string
  description = "Role for pubsub admin"
  default     = "roles/pubsub.publisher"
}


variable "service_account_scopes" {
  type        = list(string)
  description = "Scopes for the service account"
  default     = ["logging-write", "monitoring-write", "pubsub"]
}


# DNS record type

variable "managed_zone_name" {
  type        = string
  description = "Name of the DNS managed zone"
}

variable "dns_record_name" {
  type        = string
  description = "Name of the DNS record"
}

variable "dns_record_type" {
  type        = string
  description = "Type of the DNS record"
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL for the DNS record"
}



# cloud func
variable "vpc_access_connector_name" {
  type        = string
  description = "Name of the VPC access connector"
  default     = "cf-connector-dum"
}

variable "vpc_access_connector_ip_cidr_range" {
  type        = string
  description = "IP CIDR range for the VPC access connector"
  default     = "10.8.0.0/28"
}


variable "cloud_function_service_account_id" {
  type        = string
  description = "Account ID for the Cloud Function service account"
  default     = "cloud-function-sa-v22"
}

variable "cloud_function_service_account_display_name" {
  type        = string
  description = "Display name for the Cloud Function service account"
  default     = "Cloud Function Service Account"
}

variable "cloud_function_invoker_role" {
  type        = string
  description = "Role for Cloud Function invoker"
  default     = "roles/cloudfunctions.invoker"
}





variable "cloud_run_invoker_role" {
  type        = string
  description = "Role for Cloud Run invoker"
  default     = "roles/run.invoker"
}

variable "vpc_access_user_role" {
  type        = string
  description = "Role for VPC access user"
  default     = "roles/vpcaccess.user"
}

variable "pubsub_topic_name" {
  type        = string
  description = "Name of the Cloud Pub/Sub topic"
  default     = "verify6"
}

variable "pubsub_subscription_name" {
  type        = string
  description = "Name of the Cloud Pub/Sub subscription"
  default     = "dummy-subscription-v22"
}

variable "pubsub_subscription_ack_deadline_seconds" {
  type        = number
  description = "Acknowledgment deadline for the Cloud Pub/Sub subscription"
  default     = 10
}




variable "pubsub_message_retention_duration" {
  type        = string
  description = "Duration for retaining messages in the Cloud Pub/Sub topic"
  default     = "604800s"  
}



variable "function_bucket_name" {
  type        = string
  description = "Name of the Google Storage bucket containing the function ZIP file"
  default     = "verify-bucket6"  
}

variable "function_zip_name" {
  type        = string
  description = "Name of the ZIP file containing the function source code"
  default     = "function-source.zip"  
}





variable "cloud_function_name" {
  type        = string
  description = "Name of the Cloud Function"
  default     = "dummy-tf-v22"  
}

variable "cloud_function_description" {
  type        = string
  description = "Description of the Cloud Function"
  default     = "A Cloud Function triggered by Pub/Sub"  
}

variable "cloud_function_runtime" {
  type        = string
  description = "Runtime for the Cloud Function"
  default     = "nodejs20"  # Default runtime
}

variable "cloud_function_entry_point" {
  type        = string
  description = "Entry point for the Cloud Function"
  default     = "funcemail"  
}




variable "cloud_function_trigger_region" {
  type        = string
  description = "Region where the Cloud Function is triggered"
  default     = "us-east1"  
}

variable "cloud_function_event_type" {
  type        = string
  description = "Event type for triggering the Cloud Function"
  default     = "google.cloud.pubsub.topic.v1.messagePublished"  
}

variable "cloud_function_retry_policy" {
  type        = string
  description = "Retry policy for the Cloud Function"
  default     = "RETRY_POLICY_RETRY"  
}


variable "cloud_function_mailgun_api_key" {
  type        = string
  description = "Mailgun API key for the Cloud Function environment"
  default     = "a2e63c20ea328739a107e2be4f0a8b10-309b0ef4-31a65dab"  
}

variable "vpcs" {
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
  description = "Map of VPC configurations"
}






# ---------------------------------------------------------------------
# Multiple VPC's in the same state file logic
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

# variable "zone" {
#   description = "Google Cloud zone"
#   type        = string
# }


# variable "routing_mode" {
#   description = "Routing mode for the VPC"
#   type        = string
#   default     = "REGIONAL"  
# }

# variable "machine_type" {
#   description = "Machine type for the GCE instance"
#   type        = string
#   default     = "e2-medium"
# }

# variable "boot_disk_image" {
#   description = "Image for the boot disk of the GCE instance"
#   type        = string
#   default     = "webapp-image"
# }

# variable "boot_disk_type" {
#   description = "Type of the boot disk for the GCE instance"
#   type        = string
#   default     = "pd-balanced"
# }

# variable "boot_disk_size" {
#   description = "Size of the boot disk for the GCE instance (in GB)"
#   type        = number
#   default     = 100
# }

# variable "route_dest_range" {
#   description = "Destination IP range for the default route"
#   type        = string
#   default     = "0.0.0.0/0"
# }

# variable "route_next_hop_gateway" {
#   description = "Next hop gateway for the default route"
#   type        = string
#   default     = "default-internet-gateway"
# }

# variable "webapp_firewall_ports" {
#   description = "List of ports for the web application firewall rule"
#   type        = list(string)
#   default     = ["3000"]
# }

# variable "ssh_firewall_ports" {
#   description = "List of ports for the SSH firewall rule"
#   type        = list(string)
#   default     = ["22"]
# }


# variable "instance_tags" {
#   description = "List of tags for the Google Compute Engine instance"
#   type        = list(string)
#   default     = ["csye6225"]
# }

# variable "webapp_firewall_protocols" {
#   description = "List of protocols for the web application firewall rule"
#   type        = list(string)
#   default     = ["tcp"]
# }

# variable "webapp_firewall_source_ranges" {
#   description = "List of source IP ranges for the web application firewall rule"
#   type        = list(string)
#   default     = ["0.0.0.0/0"]
# }

# variable "ssh_firewall_protocols" {
#   description = "List of protocols for the SSH firewall rule"
#   type        = list(string)
#   default     = ["tcp"]
# }

# variable "ssh_firewall_source_ranges" {
#   description = "List of source IP ranges for the SSH firewall rule"
#   type        = list(string)
#   default     = ["0.0.0.0/0"]
# }





# variable "vpcs" {
#   description = "Map of VPC configurations"
#   type        = map(object({
#     project_id            = string
#     vpc_name              = string
#     webapp_subnet_name    = string
#     webapp_subnet_cidr    = string
#     db_subnet_name        = string
#     db_subnet_cidr        = string
#     network_default_name  = string
#     instance_name_prefix  = string
#   }))

# }


# # variable "vpcs" {
# #   description = "Map of VPC configurations"
# #   type        = map(object({
# #     project_id            = string
# #     vpc_name              = string
# #     webapp_subnet_name    = string
# #     webapp_subnet_cidr    = string
# #     db_subnet_name        = string
# #     db_subnet_cidr        = string
# #   }))
# #   default     = {}
# # }


