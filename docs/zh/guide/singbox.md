# sing-box

## 两种格式

| 格式 | 文件 | 加载方式 | 说明 |
| --- | --- | --- | --- |
| **source** | `Singbox/*.json` | `"format": "source"` | 纯 JSON，可读可 diff。**本仓库直接提供。** |
| **binary** | `*.srs` | `"format": "binary"` | 由 JSON 编译而来。更小、加载更快，但不可读。**不提供**，需自行编译。 |

两种形态承载完全相同的规则。`Singbox/*.json` 由 `scripts/build.sh` 从 `rules/*.list` 生成，与 `Clash/`、`Shadowrocket/` 同源。

## 文件清单

每个服务都拆成**纯域名**和**纯 IP**两个文件：

| 文件 | 条目 | 内容 | 能用于 `dns.rules`？ |
| --- | --- | --- | --- |
| `openai.json` | 15 | 域名 | ✅ |
| `claude.json` | 41 | 域名 | ✅ |
| `claude-ip.json` | 2 | `160.79.104.0/21`、`2607:6bc0::/32` | ❌ 仅路由 |
| `apple-intelligence.json` | 25 | 域名 | ✅ |
| `apple-intelligence-ip.json` | 1 | `17.0.0.0/8` | ❌ 仅路由 |
| `ai-proxy.json` | 56 | OpenAI + Claude 域名 | ✅ |
| `ai-proxy-ip.json` | 2 | Claude 的 IP 段 | ❌ 仅路由 |

`openai.list` 里没有 `IP-CIDR` 条目，所以没有 `openai-ip.json`。

## 为什么要拆

`ip_cidr` 在 DNS 规则里属于 **Legacy Address Filter Field**。sing-box 1.14.0 起弃用、1.16.0 移除；而且**只含 `ip_cidr` 的规则集**在 `dns.rules` 里被引用时，如果不带 `match_response`，会**启动即被拒绝**。

拆开之后，域名文件里不含该字段，同一个文件在 `route.rules` 和 `dns.rules` 里都能直接用，不会踩到这条校验。

**`route.rules` 完全不受影响。** 如果你只是做流量分流，`ip_cidr` 在路由规则里一直都能用——拆分只是意味着现在要引用两个规则集，而不是一个。

## 路由规则（最常见用法）

域名文件**和**它的 ip 伴生文件一起引用，这样按 IP 直连（不解析域名）的客户端也能兜住：

```json
{
  "route": {
    "rule_set": [
      {
        "tag": "ai-proxy",
        "type": "remote",
        "format": "source",
        "url": "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Singbox/ai-proxy.json",
        "download_detour": "proxy",
        "update_interval": "1d"
      },
      {
        "tag": "ai-proxy-ip",
        "type": "remote",
        "format": "source",
        "url": "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Singbox/ai-proxy-ip.json",
        "download_detour": "proxy",
        "update_interval": "1d"
      }
    ],
    "rules": [
      { "rule_set": ["ai-proxy", "ai-proxy-ip"], "outbound": "proxy" }
    ],
    "final": "direct"
  }
}
```

OpenAI 与 Claude 分别走不同节点：

```json
"rules": [
  { "rule_set": ["openai"], "outbound": "OpenAI" },
  { "rule_set": ["claude", "claude-ip"], "outbound": "Claude" }
]
```

Apple Intelligence 指向美国节点，且必须放在任何 `apple` / `icloud` 规则**之前**：

```json
{ "rule_set": ["apple-intelligence", "apple-intelligence-ip"], "outbound": "US" }
```

## DNS 规则

这里**只用**域名文件，绝不要用 `-ip` 那个：

```json
{
  "dns": {
    "rules": [
      { "rule_set": ["ai-proxy"], "action": "route", "server": "remote" }
    ]
  }
}
```

如果确实需要在 DNS 里做 IP 匹配，不要直接把 DNS 规则指向 `ai-proxy-ip.json`，而要用 1.14 的响应匹配写法——先 `evaluate` 拿到应答，再匹配应答内容：

```json
{
  "dns": {
    "rules": [
      { "action": "evaluate", "server": "remote" },
      { "match_response": true, "rule_set": ["ai-proxy-ip"], "action": "route", "server": "remote" },
      { "action": "route", "server": "remote" }
    ]
  }
}
```

不加 `match_response` 的话，`-ip` 规则集匹配的是**查询**而不是**应答**，也就是那个已被弃用的旧行为。

## 二进制 `.srs`

`.srs` 刻意**不进版本库**：它是二进制，无法在 diff 里 review；换个 sing-box 版本重编译字节就不同，会让 `scripts/build.sh --check` 的校验失去意义，也会把 git 历史撑大。

```bash
bash scripts/build-srs.sh
# -> Singbox/dist/*.srs（域名文件和 -ip 文件都会编译）
```

也可以手动执行：

```bash
sing-box rule-set compile --output claude.srs Singbox/claude.json
```

然后指向本地文件：

```json
{
  "tag": "claude",
  "type": "local",
  "format": "binary",
  "path": "/etc/sing-box/claude.srs"
}
```

或者把 `.srs` 自行托管（挂到 GitHub Release 就行），用 `"type": "remote"` + `"format": "binary"` 拉取。

## 三个注意事项

- **最低版本。** 生成的 JSON 用规则集 `version: 2`，需要 **sing-box 1.10.0 及以上**。如果还在 1.8 / 1.9，生成后把 `"version": 2` 改成 `"version": 1`，其余内容完全一致。
- **`download_detour`。** 不写的话规则集会走直连下载，在 `raw.githubusercontent.com` 被墙的环境下基本拉不下来。指向你给 AI 流量用的同一个出站。
- **规则顺序。** `rule_set` 规则必须放在 `{"geoip": ["cn"], "outbound": "direct"}` 这类兜底规则和 `"final": "direct"` **之前**，否则永远匹配不到。

## 被丢弃的字段

`rules/*.list` 里的 `no-resolve` 在 sing-box 没有对应写法，已省略。这不影响行为：sing-box 只在目标已经是 IP 时才匹配 `ip_cidr`，本身不会主动触发 DNS 解析。

域名条目按 `domain` / `domain_suffix` / `domain_keyword` 各归一个数组。sing-box 的规则集只要**任意一条**命中就算命中，所以这样分组语义完全等价，同时保持可读。

改完配置先校验再重启：

```bash
sing-box check -c config.json
```
