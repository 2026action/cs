# CLI Proxy API + Cloudflare Tunnel — Back4app Containers 部署

## 概述

cli-proxy-api + cloudflared 合体容器，一键部署到 Back4app Containers，通过 Cloudflare Tunnel 提供稳定域名。

## 环境变量

在 Back4app 控制台 → App → Settings → Environment Variables 中设置：

| 变量名 | 必填 | 说明 |
|--------|:-:|------|
| `PGSTORE_DSN` | ✅ | PostgreSQL 连接串（Supabase Session Pooler） |
| `MANAGEMENT_PASSWORD` | ✅ | 管理面板密码 |
| `TUNNEL_TOKEN` | ✅ | Cloudflare Tunnel Token |

可选：

| 变量名 | 默认值 | 说明 |
|--------|--------|------|
| `PORT` | `8317` | cli-proxy-api 端口 |
| `HOST` | 空（全部接口） | 绑定地址 |
| `DEBUG` | `false` | 调试日志 |

## 部署步骤

1. **创建 Tunnel**（如果还没有）：
   - 访问 https://dash.cloudflare.com/ → Zero Trust → Access → Tunnels
   - 点 **Create a tunnel**，选 Cloudflared，取名如 `cli-proxy`
   - 复制生成的 Token
   - **Public Hostname**：添加域名（如 `back4.cfcdn.eu.cc`），服务类型 HTTP，URL 填 `localhost:8317`

2. **推送到 GitHub**，在 Back4app 创建 App

3. **设置环境变量**（全部在 Back4app 面板填）：
   - `PGSTORE_DSN` = 你的 Supabase 连接串
   - `MANAGEMENT_PASSWORD` = 密码
   - `TUNNEL_TOKEN` = 刚才复制的 Token

4. **部署完成**

## 工作原理

```
用户 → Cloudflare → Tunnel → cloudflared → localhost:8317 → cli-proxy-api
                                                           → PostgreSQL
```