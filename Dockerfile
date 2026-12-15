# searxng publishes dated builds only; pin the exact build and its
# multi-arch index digest.
FROM docker.io/searxng/searxng:2026.12.6-410179429@sha256:649ac027b32c7175cd21f7dfb52d2aac208a4366d8fdb5df9861320b8c377581

# The SearXNG image is Void Linux-based (no apk/apt). Download a static
# Caddy binary for Host header rewriting (the OpenHost router strips Host
# and sets X-Forwarded-Host; SearXNG needs them to match for correct URLs).
# The checksum is from Caddy's published caddy_2.11.9_checksums.txt. The
# image's busybox sha512sum has no -c, so compare the hash directly.
ARG CADDY_VERSION=2.11.9
ARG CADDY_SHA512=0e85544340290a16ce4bfb76fe7d65e9de1bf3a6e67f5ccfff30b30d27ea4c73e078077b7bf3e58ae60b6b12e44327705287059c775bca5782e8ee85ea7edd75
RUN mkdir -p /usr/local/bin && \
    wget -qO /tmp/caddy.tar.gz "https://github.com/caddyserver/caddy/releases/download/v${CADDY_VERSION}/caddy_${CADDY_VERSION}_linux_amd64.tar.gz" && \
    test "$(sha512sum /tmp/caddy.tar.gz | cut -d ' ' -f 1)" = "${CADDY_SHA512}" && \
    tar -xzf /tmp/caddy.tar.gz -C /usr/local/bin caddy && \
    chmod +x /usr/local/bin/caddy && \
    rm /tmp/caddy.tar.gz

# Copy our startup wrapper and Caddyfile
COPY start.sh /app/start.sh
COPY Caddyfile /app/Caddyfile
RUN chmod +x /app/start.sh

EXPOSE 3000

ENTRYPOINT []
CMD ["/app/start.sh"]
