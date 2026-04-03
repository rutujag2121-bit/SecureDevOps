output "vm_name" {
  description = "Name of the provisioned VM"
  value       = google_compute_instance.app_vm.name
}

output "vm_id" {
  description = "Self-link ID of the VM"
  value       = google_compute_instance.app_vm.id
}

output "public_ip" {
  description = "Static external IP address of the VM"
  value       = google_compute_address.static_ip.address
}

output "kibana_url" {
  description = "Public URL to access Kibana UI"
  value       = "http://${google_compute_address.static_ip.address}:5601"
}

output "frontend_url" {
  description = "URL to access the frontend application"
  value       = "http://${google_compute_address.static_ip.address}:3000"
}

output "backend_url" {
  description = "URL to access the backend API"
  value       = "http://${google_compute_address.static_ip.address}:5000"
}

output "ssh_command" {
  description = "SSH command to connect to the VM"
  value       = "ssh ubuntu@${google_compute_address.static_ip.address}"
}