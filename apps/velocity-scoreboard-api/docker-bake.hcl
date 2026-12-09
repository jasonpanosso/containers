variable "APP" {
  default = "velocity-scoreboard-api"
}

variable "VERSION" {
  // renovate-git-tag: depName=NEZNAMY/VelocityScoreboardAPI
  default = "2.1.2"
}

// commit of the VERSION tag
variable "VERSION_COMMIT" {
  default = "59ea85176e006904b527dcc3d4ea3cd407faa319"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  args = {
    VERSION = "${VERSION}"
    VERSION_COMMIT = "${VERSION_COMMIT}"
    SOURCE_DATE_EPOCH = "0"
  }
  labels = {
    "org.opencontainers.image.version" = "${VERSION}"
    "org.opencontainers.image.revision" = "${VERSION_COMMIT}"
    "org.opencontainers.image.licenses" = "Apache-2.0"
  }
}

target "image-local" {
  inherits = ["image"]
  output = ["type=docker,rewrite-timestamp=true"]
  tags = ["${APP}:${VERSION}"]
}

target "image-all" {
  inherits = ["image"]
  output = ["type=image,rewrite-timestamp=true"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
