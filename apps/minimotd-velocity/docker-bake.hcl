variable "APP" {
  default = "minimotd-velocity"
}

variable "VERSION" {
  // renovate-git-tag: depName=jpenilla/MiniMOTD
  default = "v2.4.0"
}

// commit of the VERSION tag
variable "VERSION_COMMIT" {
  default = "3fe8416f65ecf18a8cc8d960c5f0272c47ff8097"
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
    "org.opencontainers.image.licenses" = "MIT"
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
