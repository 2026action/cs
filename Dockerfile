FROM eceasy/cli-proxy-api:latest

# Entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8317

# Default env
ENV PORT=8317
ENV HOST=""
ENV DEBUG=false

ENTRYPOINT ["/entrypoint.sh"]