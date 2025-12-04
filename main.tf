

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}


provider "docker" {
  
}

# Réseau Docker
resource "docker_network" "ia_network" {
  name = "ia-network"
  driver = "bridge"
}

# Volume Docker pour Ollama
resource "docker_volume" "ollama_storage" {
  name = "ollama_storage"
}

# Volume Docker pour Open WebUI
resource "docker_volume" "webui_storage" {
  name = "webui_storage"
}

# Service 1 : Ollama
resource "docker_container" "ollama" {
  name    = "mon-moteur-ia"
  image   = "ollama/ollama:latest"
  restart = "always"

  ports {
    internal = 11434
    external = 11434
  }

  volumes {
    host_path      = docker_volume.ollama_storage.mountpoint
    container_path = "/root/.ollama"
  }

  networks_advanced {
    name = docker_network.ia_network.name
  }
}

# Service 2 : Open WebUI
resource "docker_container" "open_webui" {
  name    = "mon-interface-web"
  image   = "ghcr.io/open-webui/open-webui:main"
  restart = "always"

  ports {
    internal = 8080
    external = 3000
  }

  env = [
    "OLLAMA_BASE_URL =http://ollama:11434"
  ]

  volumes {
    host_path      = docker_volume.webui_storage.mountpoint
    container_path = "/app/backend/data"
  }

  networks_advanced {
    name = docker_network.ia_network.name
  }

  depends_on = [
    docker_container.ollama
  ]
}
