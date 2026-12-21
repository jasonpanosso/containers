# syntax=docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# check=error=true

# VelocityScoreboardAPI plugin jar built from source
FROM scratch AS src
ARG VERSION
ARG VERSION_COMMIT
# fails unless the tag still points at the pinned commit; keeps .git because
# the build derives its version suffix from git tags
ADD --keep-git-dir=true --checksum=${VERSION_COMMIT} https://github.com/NEZNAMY/VelocityScoreboardAPI.git#${VERSION} /

FROM --platform=$BUILDPLATFORM docker.io/library/eclipse-temurin:25.0.5.1_2-jdk-noble@sha256:4b8048a40721206a8880e8cd3a6a699fb3d94be4afb5c8ff587bbd8b303149a1 AS plugin
SHELL ["/bin/bash", "-eo", "pipefail", "-c"]
ARG VERSION
COPY --from=src / /src
WORKDIR /src
RUN ./gradlew --no-daemon --console=plain :plugin:shadowJar \
    && mkdir /out \
    && cp "target/VelocityScoreboardAPI-${VERSION}.jar" /out/velocity-scoreboard-api.jar

FROM scratch
COPY --from=plugin --chmod=0644 /out/velocity-scoreboard-api.jar /velocity-scoreboard-api.jar
COPY --from=src --chmod=0644 /LICENSE /LICENSE
