FROM ghcr.io/llukas22/jellyswarrm:latest

WORKDIR /app
COPY start.sh /app/start-unified.sh
RUN chmod 755 /app/start-unified.sh

EXPOSE 3000
ENTRYPOINT ["/app/start-unified.sh"]
