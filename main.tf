terraform {
  required_version = ">= 1.5"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7.0"
    }
  }
}

# Windows Docker Desktop engine. Docker CLI on this machine uses the same pipe.
provider "docker" {
  host = "npipe:////.//pipe//docker_engine"
}

locals {
  # Docker Desktop accepts Windows paths with forward slashes for bind mounts.
  nginx_configuration = replace(abspath("${path.module}/nginx/default.conf"), "\\", "/")
}

resource "docker_network" "private_network" {
  name = "secure_web_network"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# Run 'docker build -t secure-web-flask:1.0 ./flask' once before terraform apply.
# The image is built from the application source in this repository.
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

  # No ports block: backend is not published on the Windows host.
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

  # User-defined bind mount for Nginx reverse proxy configuration.
  volumes {
    host_path      = local.nginx_configuration
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }

  depends_on = [docker_container.flask]
}
