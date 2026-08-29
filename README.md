# CLI Proxy API — 部署（支持 Cloudflare Tunnel / 直连两种模式）

## 概述

cli-proxy-api 容器，支持两种部署模式：

- **直连模式**（默认，不设 `TUNNEL_TOKEN`）：直接监听端口，由容器平台（Back4app / Apply.Build / Render 等）提供公网域名
- **Tunnel 模式**（设置 `TUNNEL_TOKEN`）：容器内启动 cloudflared，通过 Cloudflare Tunnel 用自己的域名接入，无需依赖平台域名，也能绕开平台/源站对入站接入的限制

镜像内已内置 cloudflared 二进制，两种模式共用同一个 Dockerfile，按是否设置 `TUNNEL_TOKEN` 自动切换。

## 环境变量

| 变量名 | 必填 | 说明 |
|--------|:-:|------|
| `MANAGEMENT_PASSWORD` | ✅ | 管理面板密码 |

可选：

| 变量名 | 默认值 | 说明 |
|--------|--------|------|
| `TUNNEL_TOKEN` | 留空（直连模式） | Cloudflare Tunnel token。设置后启动 cloudflared tunnel，走 CF 接入；留空则为纯直连模式 |
| `PGSTORE_DSN` | 留空 | PostgreSQL 连接串（可选）。单实例运行不需要；只有多副本横向扩容想共享 auth/cooldown 状态时才需要（如 Supabase Session Pooler） |
| `PORT` | `8317` | cli-proxy-api 端口（若平台注入 `PORT` 会自动适配） |
| `HOST` | 空（全部接口） | 绑定地址 |
| `DEBUG` | `false` | 调试日志 |

> ⚠️ `TUNNEL_TOKEN` 等同于入口凭据，只填在平台环境变量面板，**不要提交进 Git 仓库**。

## 部署步骤（Apply.Build + Cloudflare Tunnel）

1. **Cloudflare 侧准备**：
   - 将自己的域名（如 `cfcdn.eu.cc`）接入 Cloudflare（免费计划即可，按提示改 NS）
   - Zero Trust 面板 → Networks → Tunnels → Create tunnel，拿到 `TUNNEL_TOKEN`
   - 在 tunnel 的 **Public Hostname** 添加：Subdomain=`cli`，Domain=你的域名，Type=**HTTP**，URL=`localhost:8317`（URL 不要带 `http://` 前缀）
2. 在 [Apply.Build](https://apply.build) 创建 App，连接 GitHub 仓库，构建模式选 **Dockerfile**
3. 在 app 的 **Environment Variables** 添加：
   - `MANAGEMENT_PASSWORD` = 你的管理密码
   - `TUNNEL_TOKEN` = 第 1 步拿到的 token
   - `PORT` = `8317`
4. **部署**。完成后访问 `https://cli.你的域名` 即 API，Zero Trust 面板中 tunnel 状态应显示 Connected

## 部署步骤（直连模式，以 Back4app 为例）

1. **推送到 GitHub**，在 Back4app 创建 App（选择本仓库，构建模式 Dockerfile）

2. **设置环境变量**（全部在 Back4app 面板填）：
   - `MANAGEMENT_PASSWORD` = 密码
   - （可选）`PGSTORE_DSN`，仅在多实例需共享状态时填

3. **部署完成后**，Back4app 会分配一个公网域名（通常是 `xxx.back4app.io`），访问该域名即可使用 API

> 如果你的平台支持注入 `PORT` 环境变量（如 Render/Back4app 的 web 服务），容器会自动监听该端口；否则默认 8317。

## 工作原理

直连模式：

```
用户 → 平台域名 → (平台负载均衡) → localhost:${PORT} → cli-proxy-api
```

Tunnel 模式（cloudflared 从容器内主动向外连接 Cloudflare，入站流量经隧道返回）：

```
用户 → Cloudflare 边缘 ←(出站长连接)— cloudflared(容器内) → localhost:${PORT} → cli-proxy-api
```

- 单实例：无需数据库，状态存本地文件 `~/.cli-proxy-api`
- 多实例共享状态（可选）：`PGSTORE_DSN` 指向共享 PostgreSQL
