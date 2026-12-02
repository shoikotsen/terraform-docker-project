terraform {
  required_version = ">= 1.5"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7.0"
    }
  }
}

# Docker endpoint can be overridden on Linux GitHub Actions using TF_VAR_docker_host.
variable "docker_host" {
  description = "Docker Engine endpoint for Terraform deployments"
  type        = string
  default     = "npipe:////.//pipe//docker_engine"
}

provider "docker" {
  host = var.docker_host
}

locals {
  # Supports Windows local development and Linux GitHub Actions runners.
  nginx_configuration = replace(abspath("${path.module}/nginx/default.conf"), "\\", "/")
}

resource "docker_network" "private_network" {
  name = "secure_web_network"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# Build the Flask image before terraform apply (local terminal or CI build step).
resource "docker_image" "flask" {
  name         = "secure-web-flask:1.0"
  keep_locally = true
}

resource "docker_container" "flask" {
  name  = "app"
  image = docker_image.flask.image_id

  networks_advanced {
    name    = docker_network.private_network.name
    aliases = ["app"]
  }

  # No ports block: backend is not published on the host.
}

resource "docker_container" "nginx" {
  name  = "web"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.private_network.name
  }

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  # Bind-mounted reverse-proxy config.
  volumes {
    host_path      = local.nginx_configuration
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }

  depends_on = [docker_container.flask]
}
