provider "google" {
  credentials = file(var.credentials_file)
  project     = var.project_id
  region      = var.region
}

# Single VPC logic
resource "google_compute_network" "vpc_network" {
  name                   = var.vpcs["csye-vpcc-test"].vpc_name
  auto_create_subnetworks = false
  routing_mode           = var.routing_mode
  delete_default_routes_on_create = true
}

resource "google_compute_route" "default" {
  name          = var.vpcs["csye-vpcc-test"].network_default_name
  network       = google_compute_network.vpc_network.name
  dest_range    = var.route_dest_range
  next_hop_gateway = var.route_next_hop_gateway
  priority      = 1000
}

resource "google_compute_subnetwork" "webapp_subnet" {
  name            = var.vpcs["csye-vpcc-test"].webapp_subnet_name
  network         = google_compute_network.vpc_network.name
  ip_cidr_range   = var.vpcs["csye-vpcc-test"].webapp_subnet_cidr
  region          = var.region
}

resource "google_compute_subnetwork" "db_subnet" {
  name            = var.vpcs["csye-vpcc-test"].db_subnet_name
  network         = google_compute_network.vpc_network.name
  ip_cidr_range   = var.vpcs["csye-vpcc-test"].db_subnet_cidr
  region          = var.region
}

# Retrieve VPC information
# data "google_compute_network" "vpc_network" {
#   name     = var.vpc_name
# }

# Creating service account for log and monitoring
resource "google_service_account" "logging_sa" {
  account_id   =  var.logging_sa_account_id
  display_name =  var.logging_sa_display_name
  description  =  var.logging_sa_description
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




# Compute engine instance
resource "google_compute_instance" "webapp_instance" {
  name         = var.vpcs["csye-vpcc-test"].instance_name_prefix
  machine_type = var.machine_type
  zone         = var.zone
  allow_stopping_for_update  = true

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

  metadata_startup_script =  <<-SCRIPT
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

# Firewall for 3000 http
resource "google_compute_firewall" "custom_port_firewall" {
  name    = var.webapp_firewall_name
  network = google_compute_network.vpc_network.self_link

  allow {
    protocol = var.webapp_firewall_protocols[0]
    ports    = var.webapp_firewall_ports
  }

  source_ranges = var.webapp_firewall_source_ranges
  target_tags   = var.instance_tags
}

# Firewall for denying SSH
resource "google_compute_firewall" "deny_ssh" {
  name    = var.deny_ssh_firewall_name
  network = google_compute_network.vpc_network.self_link

  allow {
    protocol = var.ssh_firewall_protocols[0]
    ports    = var.ssh_firewall_ports
  }

  source_ranges = var.ssh_firewall_source_ranges
  target_tags   = var.instance_tags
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

  deletion_protection = false
  depends_on = [google_service_networking_connection.private_vpc_connection]

  settings {
    tier = var.db_instance_tier
    availability_type = var.db_instance_availability_type
    disk_type = var.db_instance_disk_type
    disk_size = var.db_instance_disk_size

    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = google_compute_network.vpc_network.id
      enable_private_path_for_google_cloud_services = true
    }
    backup_configuration {
      enabled = true
      binary_log_enabled = true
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
  length  = 6
  special = true
  lower   = true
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

# Define DNS Record and map A record
resource "google_dns_record_set" "recordmap" {
  name         = var.dns_record_name
  type         = var.dns_record_type
  ttl          = var.dns_record_ttl
  managed_zone = data.google_dns_managed_zone.existing_my_zone.name
  depends_on   = [google_compute_instance.webapp_instance]

  rrdatas = [google_compute_instance.webapp_instance.network_interface[0].access_config[0].nat_ip]
}




# --------------------------------------------

# provider "google" {
#   credentials = file(var.credentials_file)
#   project     = var.project_id
#   region      = var.region
# }

# # Multiple VPC's in the same state file logic
# resource "google_compute_network" "vpc_network" {
#   for_each               = var.vpcs
#   project                = each.value.project_id
#   name                   = each.value.vpc_name
#   auto_create_subnetworks = false
#   routing_mode           = var.routing_mode 
#   delete_default_routes_on_create = true
# }


# resource "google_compute_route" "default" {
#   for_each      = var.vpcs
#   name          = each.value.network_default_name
#   network       = google_compute_network.vpc_network[each.key].name
#   dest_range    = var.route_dest_range
#   next_hop_gateway = var.route_next_hop_gateway
#   priority      = 1000
# }

# resource "google_compute_subnetwork" "webapp_subnet" {
#   for_each        = var.vpcs
#   name            = each.value.webapp_subnet_name
#   network         = google_compute_network.vpc_network[each.key].name
#   ip_cidr_range    = each.value.webapp_subnet_cidr
#   region          = var.region
# }

# resource "google_compute_subnetwork" "db_subnet" {
#   for_each        = var.vpcs
#   name            = each.value.db_subnet_name
#   network         = google_compute_network.vpc_network[each.key].name
#   ip_cidr_range    = each.value.db_subnet_cidr
#   region          = var.region
# }





# # Retrieve VPC information
# # data "google_compute_network" "vpc_network" {
# #   for_each = var.vpcs
# #   name     = each.value.vpc_name
# # }



# # Compute engine instance
# resource "google_compute_instance" "webapp_instance" {
#   for_each     = var.vpcs
#   name         = "${each.value.instance_name_prefix}"
#   machine_type = var.machine_type
#   zone         = var.zone


#   boot_disk {
#     initialize_params {
#       image = var.boot_disk_image  
#       type  = var.boot_disk_type
#       size  = var.boot_disk_size
#     }
#   }

#   network_interface {
#     network = google_compute_network.vpc_network[each.key].self_link
#     # Using webapp_subnet for this VPC
#     subnetwork = google_compute_subnetwork.webapp_subnet[each.key].name  
#     access_config {
      
#     }
#   }

#   tags = var.instance_tags
# }


# # firewall for 3000
# resource "google_compute_firewall" "custom_port_firewall" {
#   for_each = var.vpcs

#   name    = "http-web-custom-${each.key}"  
#   network = google_compute_network.vpc_network[each.key].self_link

#   allow {
#     protocol = var.webapp_firewall_protocols[0]
#    # application port
#     ports    = var.webapp_firewall_ports
 
#   }

#   source_ranges = var.webapp_firewall_source_ranges
#   # Target instance tag
#   target_tags   = var.instance_tags  
  

# }

# #firewall for denying ssh
# resource "google_compute_firewall" "deny-ssh" {
#   for_each = var.vpcs

#   name    = "deny-ssh-${each.key}"
#   network = google_compute_network.vpc_network[each.key].self_link

#   deny {
#     protocol = var.ssh_firewall_protocols[0]
#     ports    = var.ssh_firewall_ports  # SSH port
#   }
#  # Deny traffic from the internet
#   source_ranges = var.ssh_firewall_source_ranges
#   # Target instances tag  
#   target_tags   = var.instance_tags  
# }


# ---------------------------------------------
# Single VPC in the same state file logic

# resource "google_compute_network" "vpc_network" {
#   project                 = var.project_id
#   name                    = var.vpc_name
#   auto_create_subnetworks = false
#   routing_mode            = "REGIONAL"
#   delete_default_routes_on_create = true

# }

# resource "google_compute_subnetwork" "webapp_subnet" {
#   name          = var.webapp_subnet_name
#   network       = google_compute_network.vpc_network.name
#   ip_cidr_range = var.webapp_subnet_cidr
#   region        = var.region
# }

# resource "google_compute_subnetwork" "db_subnet" {
#   name          = var.db_subnet_name
#   network       = google_compute_network.vpc_network.name
#   ip_cidr_range = var.db_subnet_cidr
#   region        = var.region
# }

