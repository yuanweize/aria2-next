FROM alpine:3.25 AS build
ARG ARIA2_VERSION=1.37.0
ARG ARIA2_SHA256=60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b
RUN apk add --no-cache build-base curl ca-certificates xz pkgconf openssl-dev libssh2-dev libxml2-dev c-ares-dev sqlite-dev zlib-dev
RUN curl -fsSL "https://github.com/aria2/aria2/releases/download/release-${ARIA2_VERSION}/aria2-${ARIA2_VERSION}.tar.xz" -o /tmp/source.tar.xz && echo "$ARIA2_SHA256  /tmp/source.tar.xz" | sha256sum -c - && mkdir /src && tar -xJf /tmp/source.tar.xz -C /src --strip-components=1 && cd /src && ./configure --prefix=/usr/local --with-openssl --without-gnutls && make -j2 && make install DESTDIR=/stage
FROM alpine:3.25
RUN apk upgrade --no-cache && apk add --no-cache ca-certificates curl tini libstdc++ libgcc libssl3 libcrypto3 libssh2 libxml2 c-ares sqlite-libs zlib && update-ca-certificates
COPY --from=build /stage/usr/local/ /usr/local/
COPY --from=build /tmp/source.tar.xz /usr/share/aria2-next/source.tar.xz
COPY entrypoint.sh /usr/local/bin/entrypoint
RUN chmod 755 /usr/local/bin/entrypoint && aria2c --version
VOLUME ["/config", "/downloads"]
EXPOSE 6800 6888/tcp 6888/udp
HEALTHCHECK --interval=30s --timeout=5s CMD pidof aria2c >/dev/null || exit 1
ENTRYPOINT ["/sbin/tini","--","/usr/local/bin/entrypoint"]
