output "application_url" {
  value = "http://localhost:8080"
}

output "health_url" {
  value = "http://localhost:8080/health"
}

output "docker_network_name" {
  value = docker_network.private_network.name
}
