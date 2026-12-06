# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# check=error=true

ARG TARGETARCH

FROM scratch AS src
ARG VERSION
ARG VERSION_COMMIT
# fail if tag does not match pinned commit
ADD --checksum=${VERSION_COMMIT} https://github.com/szinn/BookBoss.git#${VERSION} /

# must match upstream dockerfile
FROM scratch AS tailwindcss-amd64
ADD --checksum=sha256:39e8d4e24b3c83b0a6e69e100a972fbc75d5fef8dce47b3ddac3cf92dea81fe3 \
    https://github.com/tailwindlabs/tailwindcss/releases/download/v4.2.1/tailwindcss-linux-x64 /tailwindcss

FROM scratch AS tailwindcss-arm64
ADD --checksum=sha256:d87e6486bb3f70b04ef1dcaacc4ee6548a5a15fbf521b31bc24d2c774f68a951 \
    https://github.com/tailwindlabs/tailwindcss/releases/download/v4.2.1/tailwindcss-linux-arm64 /tailwindcss

# hadolint ignore=DL3006
FROM tailwindcss-${TARGETARCH} AS tailwindcss

FROM docker.io/library/rust:1.100.1-trixie@sha256:81a87d0b3d296888fc77f27fa8cd09a17b211a77f029254cbd6e67d148ec4539 AS toolchain
SHELL ["/bin/bash", "-eo", "pipefail", "-c"]

# use cargo pkgid to match version from lockfile
FROM toolchain AS versions
WORKDIR /versions
RUN --mount=from=src,target=/src <<'EOF'
dioxus="$(cargo pkgid --manifest-path /src/Cargo.toml --offline --locked dioxus)"
echo "${dioxus##*@}" > dioxus
EOF

FROM toolchain AS dx
COPY --from=versions /versions/dioxus /versions/dioxus
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    cargo install dioxus-cli --locked --root /out \
        --version "$(cat /versions/dioxus)" \
        --features disable-telemetry

FROM toolchain AS build
ARG MOLD_VERSION
ARG PROTOBUF_COMPILER_VERSION
# need protoc & mold
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        mold=${MOLD_VERSION} \
        protobuf-compiler=${PROTOBUF_COMPILER_VERSION} \
    && rm -rf /var/lib/apt/lists/*
RUN rustup target add wasm32-unknown-unknown
COPY --from=dx /out/bin/dx /usr/local/bin/dx
COPY --from=tailwindcss --chmod=0755 /tailwindcss /usr/local/bin/tailwindcss
COPY --from=src / /src
WORKDIR /src
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    tailwindcss -i ./crates/frontend/assets/input.css -o ./crates/frontend/assets/tailwind.css \
    && dx bundle --web --package bookboss --release

FROM gcr.io/distroless/cc-debian13:nonroot@sha256:46bae1955087b0be4992274c775bbc94896c664fad4a45c0ab0cbbb6d4cf47ea
COPY --from=build /src/target/dx/bookboss/release/web/ /app/
WORKDIR /app
ENTRYPOINT ["/app/server", "server"]
