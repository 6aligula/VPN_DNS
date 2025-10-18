terraform {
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

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP Zone"
  type        = string
  default     = "us-central1-a"
}

variable "machine_type" {
  description = "Machine type for the VM"
  type        = string
  default     = "e2-micro"
}

# Firewall rules for WireGuard
resource "google_compute_firewall" "wireguard" {
  name    = "allow-wireguard"
  network = "default"

  allow {
    protocol = "udp"
    ports    = ["51820"]
  }

  allow {
    protocol = "tcp"
    ports    = ["51821"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["wireguard-vpn"]
}

# VM Instance
resource "google_compute_instance" "wireguard_vm" {
  name         = "wireguard-vpn-server"
  machine_type = var.machine_type
  zone         = var.zone

  tags = ["wireguard-vpn"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config {
      # Ephemeral public IP
    }
  }

  metadata = {
    startup-script = file("${path.module}/startup-script.sh")
  }

  service_account {
    scopes = ["cloud-platform"]
  }

  allow_stopping_for_update = true
}

output "instance_name" {
  value = google_compute_instance.wireguard_vm.name
}

output "instance_zone" {
  value = google_compute_instance.wireguard_vm.zone
}

output "external_ip" {
  value = google_compute_instance.wireguard_vm.network_interface[0].access_config[0].nat_ip
}

output "wireguard_web_ui" {
  value = "http://${google_compute_instance.wireguard_vm.network_interface[0].access_config[0].nat_ip}:51821"
}
