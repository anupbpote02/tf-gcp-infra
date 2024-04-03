# terraform {
#   experiments = [module_variable_optional_attrs]
# }

terraform {
  # required_version = "1.7.3"

  required_providers {
    google = {

      source  = "hashicorp/google"
      version = ">= 5.21.0"

    }

    google-beta = {

    source  = "hashicorp/google-beta"
    version = ">= 4.51.0"

    }

    archive = {

    source  = "hashicorp/archive"
    version = ">= 2.4.2"

    }
    
  }

  # experiments = [module_variable_optional_attrs]
}



provider "google" {
  credentials = file(var.credentials_file)
  project     = var.project_id
  region      = var.region
}

# Single VPC logic
resource "google_compute_network" "vpc_network" {
  name                            = var.vpcs["csye-vpcc-test"].vpc_name
  auto_create_subnetworks         = var.auto_create_sub #false
  routing_mode                    = var.routing_mode
  delete_default_routes_on_create = var.delete_default_routes #true
}

resource "google_compute_route" "default" {
  name             = var.vpcs["csye-vpcc-test"].network_default_name
  network          = google_compute_network.vpc_network.name
  dest_range       = var.route_dest_range
  next_hop_gateway = var.route_next_hop_gateway
  priority         = var.route_priority #1000
}

resource "google_compute_subnetwork" "webapp_subnet" {
  name          = var.vpcs["csye-vpcc-test"].webapp_subnet_name
  network       = google_compute_network.vpc_network.name
  ip_cidr_range = var.vpcs["csye-vpcc-test"].webapp_subnet_cidr
  region        = var.region
}

resource "google_compute_subnetwork" "db_subnet" {
  name          = var.vpcs["csye-vpcc-test"].db_subnet_name
  network       = google_compute_network.vpc_network.name
  ip_cidr_range = var.vpcs["csye-vpcc-test"].db_subnet_cidr
  region        = var.region
}

# Retrieve VPC information
# data "google_compute_network" "vpc_network" {
#   name     = var.vpc_name
# }









# Creating service account for log and monitoring
resource "google_service_account" "logging_sa" {
  account_id   = var.logging_sa_account_id
  display_name = var.logging_sa_display_name
  description  = var.logging_sa_description
  project      = var.project_id
}

# Binding Logging Admin role to the service account
resource "google_project_iam_binding" "logging_admin_binding" {
  project = var.project_id
  role    = var.logging_admin_role


  members = [
    "serviceAccount:${google_service_account.logging_sa.email}",
  ]
}

# Binding Monitoring Metric Writer role to the service account
resource "google_project_iam_binding" "metric_writer_binding" {
  project = var.project_id
  role    = var.metric_writer_role

  members = [
    "serviceAccount:${google_service_account.logging_sa.email}",
  ]
}

resource "google_project_iam_binding" "pubsub_binding" {
  project = var.project_id
  role    = var.pubsub_role

  members = [
    "serviceAccount:${google_service_account.logging_sa.email}",
  ]
}





# Compute engine instance
resource "google_compute_instance" "webapp_instance" {
  name                      = var.vpcs["csye-vpcc-test"].instance_name_prefix
  machine_type              = var.machine_type
  zone                      = var.zone
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = var.boot_disk_image
      type  = var.boot_disk_type
      size  = var.boot_disk_size
    }
  }

  network_interface {
    network    = google_compute_network.vpc_network.self_link
    subnetwork = google_compute_subnetwork.webapp_subnet.name
    access_config {

    }
  }

  service_account {
    email  = google_service_account.logging_sa.email
    scopes = var.service_account_scopes

  }

  tags = var.instance_tags

  metadata_startup_script = <<-SCRIPT
    #!/bin/bash

    # Get into the folder of webapp
    # # Step 0: Get into the folder of webapp
    echo "Step 0: Get into the folder of webapp"
    cd /opt/webapp-main/


    # Get CloudSQL instance connection details from metadata server
    # # Step 1: Create the .env file
    echo "Step 1: Creating  the .env file"
    echo "DB_NAME=${google_sql_database.webapp_database.name}" | sudo tee -a .env
    echo "DB_USER=${google_sql_user.webapp_user.name}" | sudo tee -a .env
    echo "DB_PASSWORD=${google_sql_user.webapp_user.password}" | sudo tee -a .env
    echo "DB_HOST=${google_sql_database_instance.webapp_db_instance.ip_address[0].ip_address}" | sudo tee -a .env

    
  SCRIPT


}



# Firewall for denying SSH
resource "google_compute_firewall" "deny_ssh" {
  name    = var.deny_ssh_firewall_name
  network = google_compute_network.vpc_network.self_link

  deny {
    protocol = var.ssh_firewall_protocols[0]
    ports    = var.ssh_firewall_ports
  }

  source_ranges = var.ssh_firewall_source_ranges
  target_tags   = var.instance_tags
}


# LB firewall

resource "google_compute_firewall" "health_lbc_webapp" {
  name    = var.firewall_name #"health-lbc-webapp"
  network = google_compute_network.vpc_network.self_link

  allow {
    protocol = var.firewall_protocol #"tcp"
    ports    = var.firewall_ports #["3000"]
  }

  source_ranges = var.firewall_source_ranges #[ "35.191.0.0/16","130.211.0.0/22"]

  target_tags = var.firewall_target_tags #["csye6225"]
}




# CloudSQL Instance
# Private Network Configuration
# resource "google_compute_network" "private_network" {

#   name     = var.vpcs["csye-vpcc-test"].vpc_name
# }

resource "google_compute_global_address" "private_ip_address" {

  name          = var.private_ip_address_name
  purpose       = var.private_ip_address_purpose
  address_type  = var.private_ip_address_type
  prefix_length = 24
  network       = google_compute_network.vpc_network.id
}

resource "google_service_networking_connection" "private_vpc_connection" {

  network                 = google_compute_network.vpc_network.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}

resource "random_id" "db_name_suffix" {
  byte_length = 4
}

# CloudSQL Instance
resource "google_sql_database_instance" "webapp_db_instance" {

  name             = "private-instance-${random_id.db_name_suffix.hex}"
  region           = var.db_instance_region
  database_version = var.db_instance_database_version

  deletion_protection = var.db_ins_del_protection #false
  depends_on          = [google_service_networking_connection.private_vpc_connection]

  settings {
    tier              = var.db_instance_tier
    availability_type = var.db_instance_availability_type
    disk_type         = var.db_instance_disk_type
    disk_size         = var.db_instance_disk_size

    ip_configuration {
      ipv4_enabled                                  = var.ipv4_enabled #false
      private_network                               = google_compute_network.vpc_network.id
      enable_private_path_for_google_cloud_services = var.ipv4_enabled_pth #true
    }
    backup_configuration {
      enabled            = var.backup_enabled #true
      binary_log_enabled = var.binary_log_enabled #true
    }
  }
}


# CloudSQL Database
resource "google_sql_database" "webapp_database" {
  name     = var.webapp_database_name
  instance = google_sql_database_instance.webapp_db_instance.name
}

# Randomly generated password for CloudSQL User
resource "random_password" "webapp_db_password" {
  length  = var.password_length #6
  special = var.special_characters #false
  lower   = var.lowercase_characters #true
}

# CloudSQL Database User
resource "google_sql_user" "webapp_user" {
  name     = var.webapp_user_name
  instance = google_sql_database_instance.webapp_db_instance.name
  password = random_password.webapp_db_password.result
}



# Define DNS Managed Zone
# Retrieve information about the existing managed zone
data "google_dns_managed_zone" "existing_my_zone" {
  name = var.managed_zone_name
}

# Retrieve Compute Engine instance information
# data "google_compute_instance" "webapp_instance" {
#   name  = var.vpcs["csye-vpcc-test"].instance_name_prefix
#   zone  = var.zone
# }


# ----------------------DNS compute----------------------------------------------- 
# Define DNS Record and map A record
# resource "google_dns_record_set" "recordmap" {
#   name         = var.dns_record_name
#   type         = var.dns_record_type
#   ttl          = var.dns_record_ttl
#   managed_zone = data.google_dns_managed_zone.existing_my_zone.name
#   depends_on   = [google_compute_instance.webapp_instance]

#   rrdatas = [google_compute_instance.webapp_instance.network_interface[0].access_config[0].nat_ip]
# }

# -----------------------------------------------------------------------------------

# Define VPC Access connector-----
resource "google_vpc_access_connector" "connector" {
  name          = var.vpc_access_connector_name          #"cf-connector-dum"
  ip_cidr_range = var.vpc_access_connector_ip_cidr_range #"10.8.0.0/28"  
  network       = google_compute_network.vpc_network.name
  region        = var.region
}







# # ---- cloud function code ---- # #

# Service account for the Cloud Function
resource "google_service_account" "cloud_function_service_account" {
  account_id   = var.cloud_function_service_account_id           #"cloud-function-sa-v22"
  display_name = var.cloud_function_service_account_display_name #"Cloud Function Service Account"
}

# permissions to the service account
resource "google_project_iam_member" "cloud_function_invoker" {
  project = var.project_id
  role    = var.cloud_function_invoker_role #"roles/cloudfunctions.invoker"
  member  = "serviceAccount:${google_service_account.cloud_function_service_account.email}"
}

# permissions to the service account for Pub/Sub Publisher role
# resource "google_project_iam_member" "pubsub_publisher" {
#   project = var.project_id
#   role    = "roles/pubsub.publisher"
#   member  = "serviceAccount:${google_service_account.cloud_function_service_account.email}"
# }

# permissions to the service account for Cloud Run Invoker role
resource "google_project_iam_member" "cloud_run_invoker" {
  project = var.project_id
  role    = var.cloud_run_invoker_role
  member  = "serviceAccount:${google_service_account.cloud_function_service_account.email}"
}

resource "google_project_iam_member" "vpc_access_user" {
  project = var.project_id
  role    = var.vpc_access_user_role
  member  = "serviceAccount:${google_service_account.cloud_function_service_account.email}"
}


# Cloud Pub/Sub Topic 
resource "google_pubsub_topic" "verify_test" {
  name                       = var.pubsub_topic_name
  message_retention_duration = var.pubsub_message_retention_duration #"604800s"
}

# Cloud Pub/Sub Subscription
resource "google_pubsub_subscription" "tf_subscription" {
  name  = var.pubsub_subscription_name
  topic = google_pubsub_topic.verify_test.name

  ack_deadline_seconds = var.pubsub_subscription_ack_deadline_seconds



}

# Data block to reference existing Google Cloud Storage bucket
data "google_storage_bucket" "function_bucket" {
  name = var.function_bucket_name #"verify-bucket6"
}

# Data block to reference the ZIP file object within the bucket
data "google_storage_bucket_object" "function_zip" {
  name   = var.function_zip_name #"function-source.zip"
  bucket = data.google_storage_bucket.function_bucket.name
}




# # --- Cloud Function creation --- ##
resource "google_cloudfunctions2_function" "tf_function" {
  name        = var.cloud_function_name #"dummy-tf-v22"
  location    = var.region
  description = var.cloud_function_description #"Cloud Function triggered by Pub/Sub"



  build_config {
    runtime     = var.cloud_function_runtime     #"nodejs20"
    entry_point = var.cloud_function_entry_point #"funcemail"
    source {
      storage_source {
        bucket = data.google_storage_bucket.function_bucket.name
        object = data.google_storage_bucket_object.function_zip.name
      }
    }
  }

  event_trigger {
    # trigger_region = "us-central1"
    trigger_region        = var.cloud_function_trigger_region #"us-east1"
    event_type            = var.cloud_function_event_type     #"google.cloud.pubsub.topic.v1.messagePublished"
    pubsub_topic          = google_pubsub_topic.verify_test.id
    service_account_email = google_service_account.cloud_function_service_account.email
    retry_policy          = var.cloud_function_retry_policy #"RETRY_POLICY_RETRY"
  }


  service_config {
    environment_variables = {
      MAILGUN_API_KEY = var.cloud_function_mailgun_api_key #"a2e63c20ea328739a107e2be4f0a8b10-309b0ef4-31a65dab"

      DB_HOST     = google_sql_database_instance.webapp_db_instance.ip_address[0].ip_address
      DB_NAME     = var.webapp_database_name
      DB_USER     = var.webapp_user_name
      DB_PASSWORD = random_password.webapp_db_password.result

    }
    vpc_connector         = google_vpc_access_connector.connector.name
    service_account_email = google_service_account.cloud_function_service_account.email
  }



}

# # cloud func end-------------------



# Autoscaler, instance group and LB


data "google_compute_image" "webapp_image" {
  name = var.boot_disk_image #"webapp-image"

}


# regional autoscaler

resource "google_compute_region_instance_template" "instance_template" {
  name                 = var.instance_template_name        #"instance-template-6"
  description          = var.instance_template_description #"Custom instance template for webapp"
  region               = var.instance_region               #"us-east1"
  instance_description = var.instance_description          #"instances created by instance template"

  machine_type = var.machine_type #"e2-medium"
  # can_ip_forward = false

  tags = var.instance_tags

  disk {
    source_image = data.google_compute_image.webapp_image.self_link
    # type  = "pd-balanced"
    disk_size_gb = var.disk_size_gb #80
    # auto_delete  = true
    # boot         = true
  }

  network_interface {
    network    = google_compute_network.vpc_network.self_link
    subnetwork = google_compute_subnetwork.webapp_subnet.name
    access_config {
      // Add access config details if needed
    }

    # network_tags = ["csye6225"]  # Add the network tag here
  }

  # scheduling {
  #   automatic_restart = true
  #   on_host_maintenance = "MIGRATE"
  # }

  # metadata = {
  #   foo = "bar"
  # }

  metadata_startup_script = <<-SCRIPT
    #!/bin/bash

    # Get into the folder of webapp
    # # Step 0: Get into the folder of webapp
    echo "Step 0: Get into the folder of webapp"
    cd /opt/webapp-main/


    # Get CloudSQL instance connection details from metadata server
    # # Step 1: Create the .env file
    echo "Step 1: Creating  the .env file"
    echo "DB_NAME=${google_sql_database.webapp_database.name}" | sudo tee -a .env
    echo "DB_USER=${google_sql_user.webapp_user.name}" | sudo tee -a .env
    echo "DB_PASSWORD=${google_sql_user.webapp_user.password}" | sudo tee -a .env
    echo "DB_HOST=${google_sql_database_instance.webapp_db_instance.ip_address[0].ip_address}" | sudo tee -a .env

    
  SCRIPT

  service_account {
    email  = google_service_account.logging_sa.email
    scopes = var.service_account_scopes
  }
}


resource "google_compute_region_health_check" "region_health" {
  name                = var.region_health_name  #"region-health-check"
  check_interval_sec  = var.check_interval_sec  #5
  timeout_sec         = var.timeout_sec         #5
  healthy_threshold   = var.healthy_threshold   #2
  unhealthy_threshold = var.unhealthy_threshold #2
  region              = var.rh_region           #"us-east1"
  http_health_check {
    request_path = var.http_request_path #"/healthz"
    port         = var.http_port         #3000
  }
}

resource "google_compute_region_instance_group_manager" "inst_server" {
  name = var.instance_group_manager_name #"instance-group-611" 

  base_instance_name        = var.base_instance_name        #"app"
  region                    = var.igm_region                #"us-east1"
  distribution_policy_zones = var.distribution_policy_zones #["us-east1-d", "us-east1-b", "us-east1-c"] # Multi-zone setup

  version {
    instance_template = google_compute_region_instance_template.instance_template.self_link
  }

  # target_size {
  #   min = 1
  #   max = 3
  # }

  named_port {
    name = var.named_port_name #"appport"
    port = var.named_port_port #3000 
  }

  auto_healing_policies {
    health_check      = google_compute_region_health_check.region_health.id
    initial_delay_sec = var.auto_healing_initial_delay_sec #300
  }
}

resource "google_compute_region_autoscaler" "inst_server_autoscaler" {
  name   = var.autoscaler_name   #"app-server-autoscaler"
  region = var.autoscaler_region #"us-east1"
  target = google_compute_region_instance_group_manager.inst_server.id

  autoscaling_policy {
    max_replicas    = var.autoscaling_max_replicas    #6
    min_replicas    = var.autoscaling_min_replicas    #3
    cooldown_period = var.autoscaling_cooldown_period #60

    cpu_utilization {
      target = var.cpu_utilization_target #0.05
    }
  }
}


# moduel for LB

# module "gce-lb-http" {
#   source  = "GoogleCloudPlatform/lb-http/google"
#   version = ">= 9.0"

#   project     = var.project_id
#   name        = var.lb_http_name
#   target_tags = var.lb_http_target_tags

#   depends_on = [
#     google_compute_region_instance_group_manager.inst_server,
#     google_compute_region_autoscaler.inst_server_autoscaler
#   ]


#   backends = {
#     default = {
#       port        = 3000
#       protocol    = "HTTP"
#       http_port   = 80
#       port_name   = "appport"
#       timeout_sec = 10
#       enable_cdn  = false

#       health_check = {
#         request_path = "/healthz"
#         port         = 3000
#       }

#       log_config = {
#         enable      = true
#         sample_rate = 1.0
#       }

#       groups = [
#         {
#           group           = google_compute_region_instance_group_manager.inst_server.instance_group
#           balancing_mode  = "UTILIZATION"
#           capacity_scaler = 1.0
#           max_utilization = 0.8
#         },
#       ]

#       iap_config = {
#         enable = false
#       }
#     }
#   }
#   ssl                             = var.lb_http_ssl
#   http_forward                    = var.lb_http_http_forward
#   managed_ssl_certificate_domains = var.lb_http_managed_ssl_certificate_domains
# }





resource "google_compute_global_address" "global_address_for_lb" {
  name= var.global_address_name #"ip-for-lb"
  ip_version = var.ip_version #"IPV4"
  
}

resource "google_compute_health_check" "global_health_check" {
  name = var.health_check_name_ghc #"health-check-for-lb"
  check_interval_sec = var.check_interval_sec_ghc #25
  healthy_threshold = var.healthy_threshold_ghc #3
  unhealthy_threshold = var.unhealthy_threshold_ghc #3
  timeout_sec = var.timeout_sec_ghc #20
  http_health_check {
    port = var.http_port_ghc #3000
    port_specification = var.port_specification_ghc #"USE_FIXED_PORT"
    proxy_header = var.proxy_header_ghc #"NONE"
    request_path = var.request_path_ghc #"/healthz"
    
  }
}

resource "google_compute_backend_service" "lb_backend_service" {
  name = var.backend_service_name #"lb-backend"
  health_checks = [google_compute_health_check.global_health_check.id]
  load_balancing_scheme = var.load_balancing_scheme #"EXTERNAL"
  port_name = var.port_name #"appport"
  protocol = var.protocol #"HTTP"
  timeout_sec = var.timeout_sec_bks #30
  backend {
    group = google_compute_region_instance_group_manager.inst_server.instance_group
    balancing_mode = var.balancing_mode #"UTILIZATION"
    capacity_scaler = var.capacity_scaler #1.0
    max_utilization = var.max_utilization #0.8
  }
  
}

resource "google_compute_url_map" "url_map" {
  name = var.url_map_name #"lb-url-map"
  default_service = google_compute_backend_service.lb_backend_service.id
  
}

resource "google_compute_target_https_proxy" "https_proxy" {
  name = var.https_proxy_name #"https-proxy-lb"
  url_map = google_compute_url_map.url_map.id
  project = var.project_id
  provider = google-beta
  ssl_certificates = [google_compute_managed_ssl_certificate.ssl_certificate.name]
  depends_on = [ google_compute_managed_ssl_certificate.ssl_certificate ]
}

resource "google_compute_global_forwarding_rule" "forwarding_rule_proxy" {
  name= var.forwarding_rule_name #"https-forward-rule"
  ip_protocol = var.ip_protocol #"TCP"
  load_balancing_scheme = var.load_balancing_fr #"EXTERNAL"
  port_range = var.port_range #"443"
  target = google_compute_target_https_proxy.https_proxy.self_link
  # ip_address = google_compute_global_address.global_address_for_lb.self_link
}


resource "google_compute_managed_ssl_certificate" "ssl_certificate" {
  provider = google-beta
  name = var.ssl_certificate_name #"google-ssl"
  project = var.project_id
  managed {
    domains = var.ssl_certificate_domains #["anupbpote.me"]
  }
  
}

# data google_compute_global_address "data_compute_address"{
#   name = google_compute_global_address.global_address_for_lb.name
# }

resource "google_dns_record_set" "recordmap" {
  name         = var.dns_record_name
  type         = var.dns_record_type
  ttl          = var.dns_record_ttl
  managed_zone = data.google_dns_managed_zone.existing_my_zone.name
  # depends_on   = [module.gce-lb-http]

  rrdatas = [google_compute_global_forwarding_rule.forwarding_rule_proxy.ip_address] 
}


# # Firewall for 3000 http
resource "google_compute_firewall" "custom_port_firewall" {
  name    = var.webapp_firewall_name
  network = google_compute_network.vpc_network.self_link

  allow {
    protocol = var.webapp_firewall_protocols[0]
    ports    = var.webapp_firewall_ports
  }

  source_ranges = [google_compute_global_forwarding_rule.forwarding_rule_proxy.ip_address]
  target_tags   = var.instance_tags
}


































# # --------------------------------------------

# # provider "google" {
# #   credentials = file(var.credentials_file)
# #   project     = var.project_id
# #   region      = var.region
# # }

# # # Multiple VPC's in the same state file logic
# # resource "google_compute_network" "vpc_network" {
# #   for_each               = var.vpcs
# #   project                = each.value.project_id
# #   name                   = each.value.vpc_name
# #   auto_create_subnetworks = false
# #   routing_mode           = var.routing_mode 
# #   delete_default_routes_on_create = true
# # }


# # resource "google_compute_route" "default" {
# #   for_each      = var.vpcs
# #   name          = each.value.network_default_name
# #   network       = google_compute_network.vpc_network[each.key].name
# #   dest_range    = var.route_dest_range
# #   next_hop_gateway = var.route_next_hop_gateway
# #   priority      = 1000
# # }

# # resource "google_compute_subnetwork" "webapp_subnet" {
# #   for_each        = var.vpcs
# #   name            = each.value.webapp_subnet_name
# #   network         = google_compute_network.vpc_network[each.key].name
# #   ip_cidr_range    = each.value.webapp_subnet_cidr
# #   region          = var.region
# # }

# # resource "google_compute_subnetwork" "db_subnet" {
# #   for_each        = var.vpcs
# #   name            = each.value.db_subnet_name
# #   network         = google_compute_network.vpc_network[each.key].name
# #   ip_cidr_range    = each.value.db_subnet_cidr
# #   region          = var.region
# # }





# # # Retrieve VPC information
# # # data "google_compute_network" "vpc_network" {
# # #   for_each = var.vpcs
# # #   name     = each.value.vpc_name
# # # }



# # # Compute engine instance
# # resource "google_compute_instance" "webapp_instance" {
# #   for_each     = var.vpcs
# #   name         = "${each.value.instance_name_prefix}"
# #   machine_type = var.machine_type
# #   zone         = var.zone


# #   boot_disk {
# #     initialize_params {
# #       image = var.boot_disk_image  
# #       type  = var.boot_disk_type
# #       size  = var.boot_disk_size
# #     }
# #   }

# #   network_interface {
# #     network = google_compute_network.vpc_network[each.key].self_link
# #     # Using webapp_subnet for this VPC
# #     subnetwork = google_compute_subnetwork.webapp_subnet[each.key].name  
# #     access_config {

# #     }
# #   }

# #   tags = var.instance_tags
# # }


# # # firewall for 3000
# # resource "google_compute_firewall" "custom_port_firewall" {
# #   for_each = var.vpcs

# #   name    = "http-web-custom-${each.key}"  
# #   network = google_compute_network.vpc_network[each.key].self_link

# #   allow {
# #     protocol = var.webapp_firewall_protocols[0]
# #    # application port
# #     ports    = var.webapp_firewall_ports

# #   }

# #   source_ranges = var.webapp_firewall_source_ranges
# #   # Target instance tag
# #   target_tags   = var.instance_tags  


# # }

# # #firewall for denying ssh
# # resource "google_compute_firewall" "deny-ssh" {
# #   for_each = var.vpcs

# #   name    = "deny-ssh-${each.key}"
# #   network = google_compute_network.vpc_network[each.key].self_link

# #   deny {
# #     protocol = var.ssh_firewall_protocols[0]
# #     ports    = var.ssh_firewall_ports  # SSH port
# #   }
# #  # Deny traffic from the internet
# #   source_ranges = var.ssh_firewall_source_ranges
# #   # Target instances tag  
# #   target_tags   = var.instance_tags  
# # }


# # ---------------------------------------------
# # Single VPC in the same state file logic

# # resource "google_compute_network" "vpc_network" {
# #   project                 = var.project_id
# #   name                    = var.vpc_name
# #   auto_create_subnetworks = false
# #   routing_mode            = "REGIONAL"
# #   delete_default_routes_on_create = true

# # }

# # resource "google_compute_subnetwork" "webapp_subnet" {
# #   name          = var.webapp_subnet_name
# #   network       = google_compute_network.vpc_network.name
# #   ip_cidr_range = var.webapp_subnet_cidr
# #   region        = var.region
# # }

# # resource "google_compute_subnetwork" "db_subnet" {
# #   name          = var.db_subnet_name
# #   network       = google_compute_network.vpc_network.name
# #   ip_cidr_range = var.db_subnet_cidr
# #   region        = var.region
# # }





# ----------------------









# resource "google_compute_firewall" "egress_vpc_connector_to_vpc_network" {
#   name    = "egress-from-vpc-connector"
#   network = google_compute_network.vpc_network.name
#    direction = "EGRESS"
#   allow {
#      protocol = "all"

#     # protocol = "tcp"
#     # ports    = ["3306","8080"]
#   }

#   
#   source_ranges = [google_vpc_access_connector.connector.ip_cidr_range]
#   destination_ranges = [google_sql_database_instance.webapp_db_instance.ip_address[0].ip_address]
#  
#   # target_tags = [var.instance_tags]

#   
# }

# resource "google_compute_firewall" "ingress_vpc_connector_to_vpc_network" {
#   name    = "ingress-from-vpc-connector"
#   network = google_compute_network.vpc_network.name

#   allow {
#      protocol = "all"

#     # protocol = "tcp"
#     # ports    = ["3306","8080"]
#   }

#   
#   source_ranges = [google_vpc_access_connector.connector.ip_cidr_range]
#   destination_ranges = [google_sql_database_instance.webapp_db_instance.ip_address[0].ip_address]
#   
#   # target_tags = [var.instance_tags]

#   
# }
