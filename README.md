# CLI Proxy API — 直接部署（无 Cloudflare Tunnel）

## 概述

cli-proxy-api 容器，直接监听端口，由容器平台（Back4app / Apply.Build / Render 等）提供公网域名。移除了 Cloudflare Tunnel，适合不想用 tunnel 的场景。

## 环境变量

| 变量名 | 必填 | 说明 |
|--------|:-:|------|
| `PGSTORE_DSN` | ✅ | PostgreSQL 连接串（Supabase Session Pooler） |
| `MANAGEMENT_PASSWORD` | ✅ | 管理面板密码 |

可选：

| 变量名 | 默认值 | 说明 |
|--------|--------|------|
| `PORT` | `8317` | cli-proxy-api 端口 |
| `HOST` | 空（全部接口） | 绑定地址 |
| `DEBUG` | `false` | 调试日志 |

## 部署步骤（以 Back4app 为例）

1. **推送到 GitHub**，在 Back4app 创建 App（选择本仓库，构建模式 Dockerfile）

2. **设置环境变量**（全部在 Back4app 面板填）：
   - `PGSTORE_DSN` = 你的 Supabase 连接串
   - `MANAGEMENT_PASSWORD` = 密码

3. **部署完成后**，Back4app 会分配一个公网域名（通常是 `xxx.back4app.io`），访问该域名即可使用 API

> 如果你的平台支持注入 `PORT` 环境变量（如 Render/Back4app 的 web 服务），容器会自动监听该端口；否则默认 8317。

## 工作原理

```
用户 → 平台域名 → (平台负载均衡) → localhost:${PORT} → cli-proxy-api
                                                    → PostgreSQL
```