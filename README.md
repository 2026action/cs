# CLI Proxy API — 直接部署（无 Cloudflare Tunnel）

## 概述

cli-proxy-api 容器，直接监听端口，由容器平台（Back4app / Apply.Build / Render 等）提供公网域名。移除了 Cloudflare Tunnel，适合不想用 tunnel 的场景。

## 环境变量

| 变量名 | 必填 | 说明 |
|--------|:-:|------|
| `MANAGEMENT_PASSWORD` | ✅ | 管理面板密码 |

可选：

| 变量名 | 默认值 | 说明 |
|--------|--------|------|
| `PGSTORE_DSN` | 留空 | PostgreSQL 连接串（可选）。单实例运行不需要；只有多副本横向扩容想共享 auth/cooldown 状态时才需要（如 Supabase Session Pooler） |
| `PORT` | `8317` | cli-proxy-api 端口（若平台注入 `PORT` 会自动适配） |
| `HOST` | 空（全部接口） | 绑定地址 |
| `DEBUG` | `false` | 调试日志 |

## 部署步骤（Apply.Build）

1. **推送到 GitHub**（本项目已在 `2026action/cs`）
2. 在 [Apply.Build](https://apply.build) 创建 App，连接 GitHub 仓库，构建模式选 **Dockerfile**
3. 在 app 的 **Environment Variables** 添加：
   - `MANAGEMENT_PASSWORD` = 你的管理密码
   - `PORT` = `8317`（Dockerfile 已 EXPOSE，为确保平台路由到正确端口）
4. **部署**。完成后 Apply.Build 分配 `xxx.apps.apply.build` 域名，访问即 API

> Apply.Build 与 Back4app/Render 一样是**纯界面配置制**：不支持项目内 `apply.yaml`/`render.yaml` 之类的配置文件，Dockerfile + 环境变量在面板里填即可。

## 部署步骤（以 Back4app 为例）

1. **推送到 GitHub**，在 Back4app 创建 App（选择本仓库，构建模式 Dockerfile）

2. **设置环境变量**（全部在 Back4app 面板填）：
   - `MANAGEMENT_PASSWORD` = 密码
   - （可选）`PGSTORE_DSN`，仅在多实例需共享状态时填

3. **部署完成后**，Back4app 会分配一个公网域名（通常是 `xxx.back4app.io`），访问该域名即可使用 API

> 如果你的平台支持注入 `PORT` 环境变量（如 Render/Back4app 的 web 服务），容器会自动监听该端口；否则默认 8317。

## 工作原理

```
用户 → 平台域名 → (平台负载均衡) → localhost:${PORT} → cli-proxy-api
```

- 单实例：无需数据库，状态存本地文件 `~/.cli-proxy-api`
- 多实例共享状态（可选）：`PGSTORE_DSN` 指向共享 PostgreSQL