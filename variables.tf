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

variable "route_priority" {
  type    = number
  default = 1000
}


variable "auto_create_sub" {
  type    = bool
  default = false
}

variable "delete_default_routes" {
  type    = bool
  default = true
}

# variable "machine_type" {
#   type        = string
#   default     = "e2-medium"
#   description = "Machine type for the GCE instance"
# }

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

variable "db_ins_del_protection" {
  type    = bool
  default = false
}

variable "ipv4_enabled" {
  type    = bool
  default = false
}

variable "ipv4_enabled_pth" {
  type    = bool
  default = true
}

variable "backup_enabled" {
  type    = bool
  default = true
}

variable "binary_log_enabled" {
  type    = bool
  default = true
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
  default     = "nodejs20" # Default runtime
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





# Variables for autoscaler, instance_group and LB

variable "instance_template_name" {
  type        = string
  description = "Name for the instance template"
  default     = "instance-template-6"
}

variable "instance_template_description" {
  type        = string
  description = "Description for the instance template"
  default     = "Custom instance template for webapp"
}

variable "instance_region" {
  type        = string
  description = "Region for the instance template"
  default     = "us-east1"
}


variable "machine_type" {
  type        = string
  description = "Machine type for the instance template"
  default     = "e2-medium"
}
# same as compute instance


variable "disk_size_gb" {
  type        = number
  description = "Disk size (in GB) for the instance template"
  default     = 80
}

variable "instance_description" {
  type        = string
  description = "Description assigned to instances created by instance template"
  default     = "instances created by instance template"
}





#region health check

variable "region_health_name" {
  type        = string
  description = "Name for the region health check"
  default     = "region-health-check"
}

variable "check_interval_sec" {
  type        = number
  description = "Interval in seconds between each health check"
  default     = 5
}

variable "timeout_sec" {
  type        = number
  description = "Timeout in seconds for each health check"
  default     = 5
}

variable "healthy_threshold" {
  type        = number
  description = "Number of consecutive successful health checks to be considered healthy"
  default     = 2
}

variable "unhealthy_threshold" {
  type        = number
  description = "Number of consecutive failed health checks to be considered unhealthy"
  default     = 2
}

variable "rh_region" {
  type        = string
  description = "Region in which the health check will be created"
  default     = "us-east1"
}


variable "http_request_path" {
  type        = string
  description = "Path to be used in HTTP health checks"
  default     = "/healthz"
}

variable "http_port" {
  type        = number
  description = "Port to be used in HTTP health checks"
  default     = 3000
}



variable "instance_group_manager_name" {
  type        = string
  description = "Name for the instance group manager"
  default     = "instance-group-611"
}

variable "base_instance_name" {
  type        = string
  description = "Base name for the instances in the instance group"
  default     = "app"
}

variable "igm_region" {
  type        = string
  description = "Region in which the instance group manager will be created"
  default     = "us-east1"
}

variable "distribution_policy_zones" {
  type        = list(string)
  description = "List of zones for distributing instances in the instance group"
  default     = ["us-east1-d", "us-east1-b", "us-east1-c"]
}


variable "named_port_name" {
  type        = string
  description = "Name for the named port"
  default     = "appport"
}

variable "named_port_port" {
  type        = number
  description = "Port number for the named port"
  default     = 3000
}

variable "auto_healing_initial_delay_sec" {
  type        = number
  description = "Initial delay in seconds for auto-healing policies"
  default     = 300
}


#compute_region_autoscaler

variable "autoscaler_name" {
  type        = string
  description = "Name for the autoscaler"
  default     = "app-server-autoscaler"
}

variable "autoscaler_region" {
  type        = string
  description = "Region for the autoscaler"
  default     = "us-east1"
}


variable "autoscaling_max_replicas" {
  type        = number
  description = "Maximum number of replicas for autoscaling"
  default     = 6
}

variable "autoscaling_min_replicas" {
  type        = number
  description = "Minimum number of replicas for autoscaling"
  default     = 3
}

variable "autoscaling_cooldown_period" {
  type        = number
  description = "Cooldown period in seconds for autoscaling"
  default     = 60
}

variable "cpu_utilization_target" {
  type        = number
  description = "Target CPU utilization for autoscaling"
  default     = 0.05
}


# resources var for LB

variable "global_address_name" {
  type    = string
  default = "ip-for-lb"
}

variable "ip_version" {
  type    = string
  default = "IPV4"
}


variable "health_check_name_ghc" {
  type    = string
  default = "health-check-for-lb"
}

variable "check_interval_sec_ghc" {
  type    = number
  default = 25
}

variable "healthy_threshold_ghc" {
  type    = number
  default = 3
}

variable "unhealthy_threshold_ghc" {
  type    = number
  default = 3
}

variable "timeout_sec_ghc" {
  type    = number
  default = 20
}

variable "http_port_ghc" {
  type    = number
  default = 3000
}

variable "port_specification_ghc" {
  type    = string
  default = "USE_FIXED_PORT"
}

variable "proxy_header_ghc" {
  type    = string
  default = "NONE"
}

variable "request_path_ghc" {
  type    = string
  default = "/healthz"
}


# backend svc

variable "backend_service_name" {
  type    = string
  default = "lb-backend"
}


variable "load_balancing_scheme" {
  type    = string
  default = "EXTERNAL"
}

variable "port_name" {
  type    = string
  default = "appport"
}

variable "protocol" {
  type    = string
  default = "HTTP"
}

variable "timeout_sec_bks" {
  type    = number
  default = 30
}


variable "balancing_mode" {
  type    = string
  default = "UTILIZATION"
}

variable "capacity_scaler" {
  type    = number
  default = 1.0
}

variable "max_utilization" {
  type    = number
  default = 0.8
}


# url map

variable "url_map_name" {
  type    = string
  default = "lb-url-map"
}

variable "https_proxy_name" {
  type    = string
  default = "https-proxy-lb"
}


#LB Forwarding

variable "forwarding_rule_name" {
  type    = string
  default = "https-forward-rule"
}

variable "ip_protocol" {
  type    = string
  default = "TCP"
}

variable "load_balancing_fr" {
  type    = string
  default = "EXTERNAL"
}

variable "port_range" {
  type    = string
  default = "443"
}

# ssl

variable "ssl_certificate_name" {
  type    = string
  default = "google-ssl"
}

variable "ssl_certificate_domains" {
  type    = list(string)
  default = ["anupbpote.me"]
}


# firewall http 3000

variable "firewall_name" {
  type    = string
  default = "health-lbc-webapp"
}

variable "firewall_protocol" {
  type    = string
  default = "tcp"
}

variable "firewall_ports" {
  type    = list(string)
  default = ["3000"]
}

variable "firewall_source_ranges" {
  type = list(string)
  default = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]
}

variable "firewall_target_tags" {
  type    = list(string)
  default = ["csye6225"]
}




#PWD Variables

variable "password_length" {
  type    = number
  default = 6
}

variable "special_characters" {
  type    = bool
  default = false
}

variable "lowercase_characters" {
  type    = bool
  default = true
}


# -----Keys variables---------------

variable "key_ring_location" {
  description = "Location for the key ring"
  type        = string
  default     = "us-east1"
}



variable "gcp_service_name" {
  description = "Name of the Google Cloud service"
  type        = string
  default     = "sqladmin.googleapis.com"
}



# -------SQL key ----------

variable "crypto_sql_key_name" {
  description = "Name of the KMS crypto key"
  type        = string
  default     = "sql-crypto-key"
}

variable "rotation_period" {
  description = "Rotation period for the crypto key"
  type        = string
  default     = "2592000s" # 30 days in seconds
}

variable "role" {
  description = "IAM role for the crypto key"
  type        = string
  default     = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
}

variable "crypto_key_purpose" {
  description = "Purpose of the KMS crypto key"
  type        = string
  default     = "ENCRYPT_DECRYPT"
}


# ---------------buckt key---------


variable "crypto_bukt_key_name" {
  description = "Name of the KMS crypto key"
  type        = string
  default     = "cloud-bucket-crypto-key"
}



variable "svc_bukt_account_email" {
  description = "Email of the service account"
  type        = string
  default     = "service-444606147206@gs-project-accounts.iam.gserviceaccount.com"
}






variable "bucket_name" {
  description = "Name of the Google Cloud Storage bucket"
  type        = string
  default     = "cloud-bucket196"
}

variable "bucket_location" {
  description = "Location for the Google Cloud Storage bucket"
  type        = string
  default     = "us-east1"
}


variable "object_name" {
  description = "Name of the Google Cloud Storage object"
  type        = string
  default     = "function-source.zip"
}

variable "source_path" {
  description = "Local path to the source file to be uploaded"
  type        = string
  default     = "C:/Users/anupb/Videos/function-source.zip"
}


# -----------VM Key-----------------------

variable "crypto_vm_key_name" {
  description = "Name of the KMS crypto key"
  type        = string
  default     = "webapp-crypto-key"
}


variable "svc_vm_account_email" {
  description = "Email of the service account for the VM"
  type        = string
  default     = "service-444606147206@compute-system.iam.gserviceaccount.com"
}

# ------------------------------------


variable "random_id_byte_length" {
  description = "Byte length for the random ID"
  type        = number
  default     = 4
}

variable "private_ip_prefix_length" {
  description = "Prefix length of the private IP address"
  type        = number
  default     = 24
}


variable "svc_networking_service" {
  description = "Service networking service to connect to"
  type        = string
  default     = "servicenetworking.googleapis.com"
}


# -----------------------------------------
# VPC map
variable "vpcs" {
  type = map(object({
    project_id           = string
    vpc_name             = string
    webapp_subnet_name   = string
    webapp_subnet_cidr   = string
    db_subnet_name       = string
    db_subnet_cidr       = string
    network_default_name = string
    instance_name_prefix = string
  }))
  description = "Map of VPC configurations"
}




















# variable "gcp_service_provider" {
#   description = "Provider for the Google Cloud service identity"
#   type        = string
#   default     = "google-beta"
# }

# # moduel LB

# variable "lb_http_source" {
#   type        = string
#   description = "Source of the HTTP load balancer module"
#   default     = "GoogleCloudPlatform/lb-http/google"
# }

# variable "lb_http_version" {
#   type        = string
#   description = "Version of the HTTP load balancer module"
#   default     = "~> 9.0"
# }

# variable "lb_http_name" {
#   type        = string
#   description = "Name of the HTTP load balancer"
#   default     = "dummy-http-lb"
# }

# variable "lb_http_target_tags" {
#   type        = list(string)
#   description = "Target tags for the HTTP load balancer"
#   default     = ["csye6225"]
# }





# variable "lb_http_ssl" {
#   type        = bool
#   description = "Enable SSL for the HTTP load balancer"
#   default     = true
# }

# variable "lb_http_http_forward" {
#   type        = bool
#   description = "Enable HTTP forwarding for the HTTP load balancer"
#   default     = false
# }

# variable "lb_http_managed_ssl_certificate_domains" {
#   type        = list(string)
#   description = "Domains for managed SSL certificates for the HTTP load balancer"
#   default     = ["anupbpote.me"]
# }






# variable "lb_http_backends" {
#   type = map(object({
#     port            = number
#     protocol        = string
#     http_port       = number
#     port_name       = string
#     timeout_sec     = number
#     enable_cdn      = bool
#     health_check    = map(string)
#     log_config      = map(any)
#     groups          = list(map(any))
#     iap_config      = map(any)
#   }))
#   description = "Backend configurations for the HTTP load balancer"
# }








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


