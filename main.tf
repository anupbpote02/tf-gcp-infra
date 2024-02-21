provider "google" {
  credentials = file(var.credentials_file)
  project     = var.project_id
  region      = var.region
}

# Multiple VPC's in the same state file logic
resource "google_compute_network" "vpc_network" {
  for_each               = var.vpcs
  project                = each.value.project_id
  name                   = each.value.vpc_name
  auto_create_subnetworks = false
  routing_mode           = var.routing_mode 
  delete_default_routes_on_create = true
}


resource "google_compute_route" "default" {
  for_each      = var.vpcs
  name          = each.value.network_default_name
  network       = google_compute_network.vpc_network[each.key].name
  dest_range    = var.route_dest_range
  next_hop_gateway = var.route_next_hop_gateway
  priority      = 1000
}

resource "google_compute_subnetwork" "webapp_subnet" {
  for_each        = var.vpcs
  name            = each.value.webapp_subnet_name
  network         = google_compute_network.vpc_network[each.key].name
  ip_cidr_range    = each.value.webapp_subnet_cidr
  region          = var.region
}

resource "google_compute_subnetwork" "db_subnet" {
  for_each        = var.vpcs
  name            = each.value.db_subnet_name
  network         = google_compute_network.vpc_network[each.key].name
  ip_cidr_range    = each.value.db_subnet_cidr
  region          = var.region
}





# Retrieve VPC information
# data "google_compute_network" "vpc_network" {
#   for_each = var.vpcs
#   name     = each.value.vpc_name
# }



# Compute engine instance
resource "google_compute_instance" "webapp_instance" {
  for_each     = var.vpcs
  name         = "${each.value.instance_name_prefix}"
  machine_type = var.machine_type
  zone         = var.zone


  boot_disk {
    initialize_params {
      image = var.boot_disk_image  
      type  = var.boot_disk_type
      size  = var.boot_disk_size
    }
  }

  network_interface {
    network = google_compute_network.vpc_network[each.key].self_link
    # Using webapp_subnet for this VPC
    subnetwork = google_compute_subnetwork.webapp_subnet[each.key].name  
    access_config {
      
    }
  }

  tags = var.instance_tags
}


# firewall for 3000
resource "google_compute_firewall" "custom_port_firewall" {
  for_each = var.vpcs

  name    = "http-web-custom-${each.key}"  
  network = google_compute_network.vpc_network[each.key].self_link

  allow {
    protocol = var.webapp_firewall_protocols[0]
   # application port
    ports    = var.webapp_firewall_ports
 
  }

  source_ranges = var.webapp_firewall_source_ranges
  # Target instance tag
  target_tags   = var.instance_tags  
  

}

#firewall for denying ssh
resource "google_compute_firewall" "deny-ssh" {
  for_each = var.vpcs

  name    = "deny-ssh-${each.key}"
  network = google_compute_network.vpc_network[each.key].self_link

  deny {
    protocol = var.ssh_firewall_protocols[0]
    ports    = var.ssh_firewall_ports  # SSH port
  }
 # Deny traffic from the internet
  source_ranges = var.ssh_firewall_source_ranges
  # Target instances tag  
  target_tags   = var.instance_tags  
}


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

