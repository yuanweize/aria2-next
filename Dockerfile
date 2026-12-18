FROM alpine:3.25
RUN apk upgrade --no-cache && apk add --no-cache aria2 ca-certificates curl tini su-exec && update-ca-certificates
COPY entrypoint.sh /usr/local/bin/entrypoint
RUN chmod 755 /usr/local/bin/entrypoint
VOLUME ["/config", "/downloads"]
EXPOSE 6800 51413/tcp 51413/udp
HEALTHCHECK --interval=30s --timeout=5s CMD pidof aria2c >/dev/null || exit 1
ENTRYPOINT ["/sbin/tini","--","/usr/local/bin/entrypoint"]
