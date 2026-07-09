FROM cloudflare/cloudflared:latest AS cloudflared

FROM eceasy/cli-proxy-api:latest

# Copy cloudflared binary (multi-arch handled by Docker)
COPY --from=cloudflared /usr/local/bin/cloudflared /usr/local/bin/cloudflared

# Entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8317

# Default env
ENV PORT=8317
ENV HOST=""
ENV DEBUG=false

ENTRYPOINT ["/entrypoint.sh"]