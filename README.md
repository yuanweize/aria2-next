# aria2-next

Modern, independently maintained container packaging for [aria2](https://github.com/aria2/aria2).

[![Build](https://github.com/yuanweize/aria2-next/actions/workflows/build.yml/badge.svg)](https://github.com/yuanweize/aria2-next/actions/workflows/build.yml)

## Design

- AMD64 and ARM64 images, weekly rebuilds with current distribution security packages.
- Persistent configuration and session state; TLS verification enabled.
- Conservative parallel HTTP defaults, resumable downloads, JSON-RPC.
- OCI SBOM and provenance on published builds.

## Quick start

```yaml
services:
  aria2:
    image: ghcr.io/yuanweize/aria2-next:latest
    restart: unless-stopped
    environment:
      RPC_SECRET: ${RPC_SECRET:?required}
    ports:
      - '127.0.0.1:6800:6800'
    volumes:
      - ./config:/config
      - ./downloads:/downloads
```

Set a strong RPC_SECRET in a local .env file before starting. Never expose RPC directly to the internet. Existing aria2.conf is preserved; review its secret, paths and hooks before migration. Back up configuration and stop the old container before mounting its session in this image. P3TERX-specific hooks and environment variables are not yet supported.

## Status

Initial implementation. Source builds use a pinned upstream release archive and SHA256. Weekly CI refreshes runtime dependencies. See [migration guide](docs/migration.md). Daily upstream release monitoring opens a review issue when a new release is detected. Dependabot tracks base images and Actions. Automatic source version bumps, signing and expanded integration tests are pending.

## License

GPL-2.0; upstream aria2 is GPL-2.0-or-later. See upstream for source and licensing details.
