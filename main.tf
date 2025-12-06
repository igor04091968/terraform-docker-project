terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.9.0"
    }
  }
}

provider "docker" {}

resource "docker_image" "flask_app_image" {
  name         = "my-flask-app:v1"
  build {
    context = "/home/igor/docker_project"
  }
}

resource "docker_container" "flask_app_container" {
  image = docker_image.flask_app_image.name
  name  = "my-flask-app-container"
  ports {
    internal = 5000
    external = 5000
  }
}
