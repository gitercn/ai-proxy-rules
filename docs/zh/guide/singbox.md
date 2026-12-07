# sing-box

sing-box 能用两种形态的规则集：

| 格式 | 文件 | 加载方式 | 说明 |
| --- | --- | --- | --- |
| **source** | `Singbox/*.json` | `"format": "source"` | 纯 JSON，可读可 diff。**本仓库直接提供。** |
| **binary** | `*.srs` | `"format": "binary"` | 由 JSON 编译而来。更小、加载更快，但不可读。**不提供**，需自行编译。 |

两种形态承载完全相同的规则。`Singbox/*.json` 由 `scripts/build.sh` 从 `rules/*.list` 生成，与 `Clash/`、`Shadowrocket/` 同源。

## source JSON（推荐）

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
      }
    ],
    "rules": [
      { "rule_set": ["ai-proxy"], "outbound": "proxy" }
    ],
    "final": "direct"
  }
}
```

OpenAI 与 Claude 分别走不同节点：

```json
{
  "route": {
    "rule_set": [
      {
        "tag": "openai",
        "type": "remote",
        "format": "source",
        "url": "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Singbox/openai.json",
        "download_detour": "proxy",
        "update_interval": "1d"
      },
      {
        "tag": "claude",
        "type": "remote",
        "format": "source",
        "url": "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Singbox/claude.json",
        "download_detour": "proxy",
        "update_interval": "1d"
      }
    ],
    "rules": [
      { "rule_set": ["openai"], "outbound": "OpenAI" },
      { "rule_set": ["claude"], "outbound": "Claude" }
    ],
    "final": "direct"
  }
}
```

Apple Intelligence 是独立规则集，指向美国节点，且必须放在任何 `apple` / `icloud` 规则**之前**：

```json
{ "rule_set": ["apple-intelligence"], "outbound": "US" }
```

## 二进制 `.srs`

`.srs` 刻意**不进版本库**：它是二进制，无法在 diff 里 review；换个 sing-box 版本重编译字节就不同，会让 `scripts/build.sh --check` 的校验失去意义，也会把 git 历史撑大。

本地编译：

```bash
bash scripts/build-srs.sh
# -> Singbox/dist/ai-proxy.srs、claude.srs、openai.srs、apple-intelligence.srs
```

脚本只是对 CLI 的封装，也可以手动执行：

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

域名条目按 `domain` / `domain_suffix` / `domain_keyword` / `ip_cidr` 各归一个数组。sing-box 的规则集只要**任意一条**命中就算命中，所以这样分组语义完全等价，同时保持可读。

改完配置先校验再重启：

```bash
sing-box check -c config.json
```
