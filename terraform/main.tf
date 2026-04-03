terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_network" "main" {
  name                    = "${var.project_name}-network"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  name          = "${var.project_name}-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.main.id
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "${var.project_name}-allow-ssh"
  network = google_compute_network.main.name
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.project_name}-vm"]
}

resource "google_compute_firewall" "allow_app_ports" {
  name    = "${var.project_name}-allow-app"
  network = google_compute_network.main.name
  allow {
    protocol = "tcp"
    ports    = ["3000", "5000", "5601", "9200", "5044", "80", "443"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.project_name}-vm"]
}

resource "google_compute_firewall" "allow_icmp" {
  name    = "${var.project_name}-allow-icmp"
  network = google_compute_network.main.name
  allow {
    protocol = "icmp"
  }
  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_address" "static_ip" {
  name   = "${var.project_name}-static-ip"
  region = var.region
}

resource "google_compute_instance" "app_vm" {
  name         = "${var.project_name}-vm"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["${var.project_name}-vm"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 50
      type  = "pd-ssd"
    }
  }

  network_interface {
    network    = google_compute_network.main.id
    subnetwork = google_compute_subnetwork.main.id
    access_config {
      nat_ip = google_compute_address.static_ip.address
    }
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${file(var.ssh_public_key_path)}"
  }

  metadata_startup_script = file("${path.module}/startup.sh")

  service_account {
    scopes = ["cloud-platform"]
  }

  labels = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
  }
}