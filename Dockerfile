FROM ghcr.io/xtls/xray-core:latest
USER root
RUN apk add --no-cache nginx
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
CMD ["/bin/sh", "/entrypoint.sh"]
