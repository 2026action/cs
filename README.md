# CLI Proxy API — Back4app Containers 部署

## 概述

基于 [eceasy/cli-proxy-api](https://hub.docker.com/r/eceasy/cli-proxy-api) Docker 镜像部署到 Back4app Containers。

## 环境变量（必填）

在 Back4app 控制台 → App → Environment Variables 中设置：

| 变量名 | 说明 | 示例 |
|--------|------|------|
| `PGSTORE_DSN` | PostgreSQL 连接串（需 IPv4 可达，Supabase 用 Session Pooler） | `postgresql://postgres.<ref>:<password>@aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require&default_query_exec_mode=simple_protocol` |
| `MANAGEMENT_PASSWORD` | 管理面板密码 | `your-password` |

## 部署步骤

1. **创建 GitHub 仓库**，将此目录内容推送到你的 GitHub
2. **登录 Back4app** → Containers
3. **Create App** → 选择该仓库
4. **Branch**: `main`（或你用的分支）
5. **Root**: `/`（Dockerfile 在根目录）
6. **设置环境变量**（PGSTORE_DSN、MANAGEMENT_PASSWORD）
7. **Create App → 部署**
8. 部署完成后，从 Back4app 提供的 URL 访问服务

## 访问地址

部署完成后，Back4app 会分配一个 `.back4app.app` 域名，可在 App Overview 中找到。