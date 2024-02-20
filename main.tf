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
  dest_range    = "0.0.0.0/0"
  next_hop_gateway = "default-internet-gateway"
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

