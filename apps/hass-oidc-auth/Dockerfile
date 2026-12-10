# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# check=error=true

# hass-oidc-auth Home Assistant integration built from source
FROM scratch AS src
ARG VERSION
ARG VERSION_COMMIT
# fails unless the tag still points at the pinned commit
ADD --checksum=${VERSION_COMMIT} https://github.com/christiaangoossens/hass-oidc-auth.git#${VERSION} /

# upstream's scripts/build: generate static/style.css with Tailwind, then ship custom_components/auth_oidc
FROM --platform=$BUILDPLATFORM docker.io/library/node:26.15.0-alpine3.24@sha256:5ad993aa6dbdfde1ee44f2e9d3cfba127e9985815965d4269b7ade77b54a8392 AS integration
SHELL ["/bin/ash", "-eo", "pipefail", "-c"]
COPY --from=src / /src
WORKDIR /src
RUN npm ci --no-audit --no-fund \
    && npm run css \
    && mkdir /out \
    && cp -r custom_components/auth_oidc/. /out/ \
    && cp LICENSE.md /out/LICENSE \
    && find /out -type d -exec chmod 0755 {} + \
    && find /out -type f -exec chmod 0644 {} +

FROM scratch
COPY --from=integration /out/ /
