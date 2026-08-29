FROM eceasy/cli-proxy-api:latest

# Install cloudflared (for Cloudflare Tunnel, optional at runtime)
ADD https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 /usr/local/bin/cloudflared
RUN chmod +x /usr/local/bin/cloudflared

# Entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8317

# Default env
ENV PORT=8317
ENV HOST=""
ENV DEBUG=false

ENTRYPOINT ["/entrypoint.sh"]
