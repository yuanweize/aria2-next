# aria2-next

English | [简体中文](README.zh-CN.md)

Modern, independently maintained container packaging for [aria2](https://github.com/aria2/aria2).

[![Build](https://github.com/yuanweize/aria2-next/actions/workflows/build.yml/badge.svg)](https://github.com/yuanweize/aria2-next/actions/workflows/build.yml)

## Design

- AMD64 and ARM64 images, weekly rebuilds with current distribution security packages.
- Persistent configuration and session state; TLS verification enabled.
- Conservative parallel HTTP defaults, resumable downloads, JSON-RPC.
- OCI SBOM and provenance on published builds.

## Architecture

```mermaid
flowchart LR
  Client["Local JSON-RPC client"] -->|"127.0.0.1:6800"| Container["tini → aria2c"]
  Container -->|"HTTPS / TLS verification"| Network["Download sources"]
  Container --- Config["/config: settings and session"]
  Container --- Files["/downloads: downloaded files"]
  Source["Pinned source archive + SHA-256"] --> Build["Alpine build"]
  Build --> OCI["GHCR: amd64 / arm64, SBOM, provenance"]
  OCI -->|"Manual: verify and pin digest"| Container
```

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

For a verified image, verify its digest with Cosign, then replace the Compose image field with `ghcr.io/yuanweize/aria2-next@sha256:<verified-digest>`. The mutable `latest` tag does not pin the verified image. Set a strong RPC_SECRET in a local .env file before starting. Never expose RPC directly to the internet. Existing aria2.conf is preserved; review its secret, paths and hooks before migration. Back up configuration and stop the old container before mounting its session in this image. P3TERX-specific hooks and environment variables are not yet supported.

## Status

Initial implementation. Source builds use a pinned upstream release archive and SHA256. The workflow is configured for weekly runtime-package refreshes and daily upstream checks, which open a review issue rather than automatically changing the source version. See the [migration guide](docs/migration.md). Published builds include OCI SBOM/provenance. Successful publish workflows also sign and verify the digest after the image is pushed. If signing fails, the image may still be available without a signature: verify the exact digest you pull with Cosign before use. The [18 December 2026 build](https://github.com/yuanweize/aria2-next/actions/runs/50320978898) recorded a successful sign-and-verify step. Check the workflow status for current rebuild availability. Dependabot tracks base images and Actions; automatic source version bumps and expanded integration tests remain pending.

## License

GPL-2.0; upstream aria2 is GPL-2.0-or-later. See upstream for source and licensing details.
