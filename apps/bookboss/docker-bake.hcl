variable "APP" {
  default = "bookboss"
}

variable "VERSION" {
  // renovate-git-tag: depName=szinn/BookBoss
  default = "v0.8.40"
}

// commit of the VERSION tag
variable "VERSION_COMMIT" {
  default = "e28ff703fd344e1b1016efcb8390c5f5e973d29e"
}

variable "MOLD_VERSION" {
  // renovate: datasource=repology depName=debian_13/mold versioning=loose
  default = "2.37.1+dfsg-1"
}

variable "PROTOBUF_COMPILER_VERSION" {
  // renovate: datasource=repology depName=debian_13/protobuf-compiler versioning=loose
  default = "3.21.12-11+deb13u1"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  args = {
    VERSION = "${VERSION}"
    VERSION_COMMIT = "${VERSION_COMMIT}"
    MOLD_VERSION = "${MOLD_VERSION}"
    PROTOBUF_COMPILER_VERSION = "${PROTOBUF_COMPILER_VERSION}"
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
