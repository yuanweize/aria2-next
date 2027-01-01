# aria2-next

[English](README.md) | 简体中文

独立维护的 [aria2](https://github.com/aria2/aria2) 容器构建项目。

[![Build](https://github.com/yuanweize/aria2-next/actions/workflows/build.yml/badge.svg)](https://github.com/yuanweize/aria2-next/actions/workflows/build.yml)

## 设计

- AMD64 与 ARM64 镜像，配置为每周刷新发行版运行依赖。
- 持久化配置和会话状态，启用 TLS 证书验证。
- 保守的 HTTP 并行下载参数、断点续传、JSON-RPC。
- 发布的 OCI 镜像提供 SBOM、构建来源证明；成功完成的发布工作流还会对镜像摘要进行无密钥签名和验证。

## 架构

```mermaid
flowchart LR
  Client["本地 JSON-RPC 客户端"] -->|"127.0.0.1:6800"| Container["tini → aria2c"]
  Container -->|"HTTPS / TLS 验证"| Network["下载来源"]
  Container --- Config["/config：配置与会话"]
  Container --- Files["/downloads：下载文件"]
  Source["固定源码归档及 SHA-256"] --> Build["Alpine 构建"]
  Build --> OCI["GHCR：amd64 / arm64、SBOM、来源证明"]
  OCI -->|"手动验证并固定镜像摘要"| Container
```

## 快速开始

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

如果需要运行已验证的镜像，请先用 Cosign 验证其摘要，再将 Compose 的 image 字段改为 `ghcr.io/yuanweize/aria2-next@sha256:<verified-digest>`；可变的 `latest` 标签不会固定已验证的镜像。启动前在本地 .env 文件设置高强度 RPC_SECRET。不要直接向公网开放 RPC。已存在的 aria2.conf 会保留；迁移前检查其密码、路径和钩子，备份配置并停止旧容器，再挂载会话。暂不支持 P3TERX 专有脚本及环境变量。

## 状态

源码构建固定上游版本和 SHA-256。工作流配置每周刷新依赖、每日检查上游新版本并创建审查 issue，不会自动变更源码版本。详见[迁移指南](docs/migration.md)。发布流程包括 OCI SBOM、构建来源证明；成功完成的发布工作流会在镜像推送后签名并验证其摘要。如果签名失败，未签名镜像仍可能已发布：使用前请通过 Cosign 验证实际拉取的镜像摘要。[2026 年 12 月 18 日构建](https://github.com/yuanweize/aria2-next/actions/runs/50320978898) 的签名与验证步骤成功。当前重建可用性以工作流状态为准。Dependabot 跟踪基础镜像与 Actions；自动升级源码版本和进一步的集成测试仍待完善。

## 许可证

GPL-2.0；上游 aria2 使用 GPL-2.0-or-later。参见 [LICENSE](LICENSE) 及上游项目源码与许可。
