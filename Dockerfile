FROM docker.io/library/debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
LABEL org.opencontainers.image.source="https://github.com/bolens/archiving-utils"
# Use maintained distribution packages. Refresh the base digest and rebuild for updates.
# hadolint ignore=DL3008
RUN apt-get update \
    && apt-get install -y --no-install-recommends bash python3 libarchive-tools \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 utils \
    && useradd --uid 10001 --gid 10001 --no-log-init --create-home utils
ENV LANG=C.UTF-8 \
    PYTHONDONTWRITEBYTECODE=1 \
    HOME=/tmp \
    XDG_CONFIG_HOME=/tmp/config \
    XDG_CACHE_HOME=/tmp/cache \
    XDG_STATE_HOME=/tmp/state \
    XDG_DATA_HOME=/tmp/data \
    XDG_RUNTIME_DIR=/tmp/runtime
WORKDIR /opt/archiving-utils
COPY lib/ ./lib/
COPY conversion/ ./conversion/
COPY util/ ./util/
COPY bin/ ./bin/
COPY VERSION LICENSE ./
COPY mcp/*.py ./mcp/
USER 10001:10001
WORKDIR /data
ENTRYPOINT ["/opt/archiving-utils/bin/archiving-utils"]
CMD ["--help"]
