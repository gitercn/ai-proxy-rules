# ai-proxy-rules

Proxy rules for **OpenAI**, **Claude** and **Apple Intelligence**, for Clash (mihomo), Shadowrocket, Surge, Loon, Stash and sing-box.

**Website: <https://ma-wenqian.github.io/ai-proxy-rules/>** — one-tap Shadowrocket install, copy-ready snippets, searchable rule list.

English | [中文](#中文说明)

---

Only AI traffic is routed through the proxy — everything else stays direct, so
you don't have to turn on global mode just to reach `api.anthropic.com`.

## Coverage

| Service | What's included |
| --- | --- |
| **OpenAI** | ChatGPT web & desktop, `api.openai.com`, platform console, Sora, login + Arkose CAPTCHA, advanced voice (LiveKit) |
| **Anthropic** | Claude web app, `api.anthropic.com` (Claude Code / SDKs), console, Artifacts / MCP Apps sandboxes, file uploads, `clau.de` short links, `claude.dev`, official sub-sites (`claude.app` / `claude.new` / `claude.site` / `claudepages.dev` / `claudestudio.com` / `antspace.dev`), Anthropic IP blocks (AS399358). Optional sections add login CAPTCHA and telemetry — shared services, each section is deletable |
| **Apple Intelligence** | Siri / Apple Intelligence backend (`guzzoni.apple.com`, `smoot.apple.com`, `siri` keyword), Private Relay (`mask*`, `apple-relay`), location (`ls.apple.com`), iCloud gateway, App Store assets. Needs a node in a supported region (e.g. US). Standalone — not part of `ai-proxy` |
| **Payment** (optional) | Stripe (`stripe.com`, `stripe.network`), PayPal (`paypal.com`, `paypalobjects.com`), Google Pay (`pay.google.com`). Standalone — **not** part of `ai-proxy`. Read the caveats in [docs/guide/payment.md](docs/guide/payment.md) before enabling it |

Every entry is commented with what it's for — see [rules/claude.list](rules/claude.list),
[rules/openai.list](rules/openai.list) and [rules/apple-intelligence.list](rules/apple-intelligence.list).

## Layout

```
rules/                  # source of truth, edited by hand
  openai.list           # also usable directly as a RULE-SET
  claude.list
  apple-intelligence.list
  ai-payment.list       # optional, standalone (not in ai-proxy)
Clash/                  # generated, except example-config.yaml and template.yaml
  ai-proxy.yaml         # OpenAI + Claude, one node for both
  openai.yaml           # OpenAI only
  claude.yaml           # Claude only
  apple-intelligence.yaml  # Apple Intelligence only (not in ai-proxy)
  ai-payment.yaml       # Payment only (optional, not in ai-proxy)
  example-config.yaml   # how to wire it up: rule-providers / proxy-groups / rules
  template.yaml         # full routing (groups + rules, no nodes); guide: docs/guide/clash-verge.md
Shadowrocket/           # generated
  ai-proxy.conf         # OpenAI + Claude
  openai.conf           # OpenAI only
  claude.conf           # Claude only
  apple-intelligence.conf  # Apple Intelligence only (not in ai-proxy)
  ai-payment.conf       # Payment only (optional, not in ai-proxy)
Singbox/                # generated, source-format rule sets (version 2)
  ai-proxy.json         # OpenAI + Claude, domains only (safe in dns.rules)
  ai-proxy-ip.json      # OpenAI + Claude, ip_cidr only (route.rules only)
  openai.json           # OpenAI only, domains only
  claude.json           # Claude only, domains only (safe in dns.rules)
  claude-ip.json        # Claude only, ip_cidr only (route.rules only)
  apple-intelligence.json     # Apple Intelligence only, domains only (not in ai-proxy)
  apple-intelligence-ip.json  # Apple Intelligence only, ip_cidr only (not in ai-proxy)
  ai-payment.json       # Payment only, domains only (optional, not in ai-proxy)
scripts/build.sh        # rules/*.list -> Clash/ + Shadowrocket/ + Singbox/
scripts/build-srs.sh    # Singbox/*.json -> Singbox/dist/*.srs (local, git-ignored)
docs/                   # website (VitePress), published to GitHub Pages
```

`rules/*.list` are RULE-SET files for Shadowrocket, Surge, Loon and Stash.
`Clash/*.yaml` are `behavior: classical` rule-provider files (a `payload:` list)
meant to be merged into your existing config. `Shadowrocket/*.conf` are
standalone configs — see below. `Singbox/*.json` are sing-box source-format
rule sets — see [docs/guide/singbox.md](docs/guide/singbox.md).

## Shadowrocket / Surge / Loon — RULE-SET

If you already have your own config, add the rule sets to it instead of
switching configs. Put these lines above your `FINAL` rule:

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/openai.list,PROXY
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/claude.list,PROXY
```

Apple Intelligence is a separate rule set — send it to a node in a supported
region (e.g. US), and put it **before** any rule that sends `apple.com` / iCloud
domains direct:

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/apple-intelligence.list,US
```

Replace `PROXY` with a policy group of your own if you want a dedicated node.

## Shadowrocket — standalone config

**On the iOS device**, open the [website](https://ma-wenqian.github.io/ai-proxy-rules/#install)
and tap an install button — Shadowrocket imports the config automatically.
(GitHub strips `shadowrocket://` links, so one-tap install lives on the site.)
Or copy a URL below and add it by hand: Shadowrocket → **Config** → **+** →
paste the URL.

**OpenAI + Claude**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/ai-proxy.conf
```

**OpenAI only**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/openai.conf
```

**Claude only**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/claude.conf
```

**Apple Intelligence only**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/apple-intelligence.conf
```

**These configs contain no servers.** Servers live in Shadowrocket's own list,
and `PROXY` resolves to whichever one is currently selected — so pick a node in
the app as usual, then switch to this config. The last rule is `FINAL,DIRECT`,
which is what keeps everything other than OpenAI and Anthropic off the proxy.
Switch back to your regular config when you need general proxying.

## Clash / mihomo

Add two sections to your own config. Full example:
[Clash/example-config.yaml](Clash/example-config.yaml).

**One node for both:**

```yaml
rule-providers:
  ai-proxy:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/ai-proxy.yaml"
    path: ./ruleset/ai-proxy.yaml

rules:
  - RULE-SET,ai-proxy,AI      # AI = your own proxy group name
```

**Separate nodes:**

```yaml
rule-providers:
  openai:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/openai.yaml"
    path: ./ruleset/openai.yaml
  claude:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/claude.yaml"
    path: ./ruleset/claude.yaml

rules:
  - RULE-SET,openai,OpenAI
  - RULE-SET,claude,Claude
```

**Apple Intelligence** (always its own provider; point it at a US node group):

```yaml
rule-providers:
  apple-intelligence:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/apple-intelligence.yaml"
    path: ./ruleset/apple-intelligence.yaml

rules:
  - RULE-SET,apple-intelligence,AppleIntelligence   # before any apple / icloud rule
```

Three things to watch:

- `RULE-SET` must come **before** catch-alls like `GEOIP,CN,DIRECT` or `MATCH`,
  otherwise it will never be reached. Apple Intelligence also has to sit above
  any `apple` / `icloud` direct rules, which overlap with its domains.
- The policy name (`AI` / `OpenAI` / `Claude` above) has to match a group that
  actually exists in your `proxy-groups`, or the config will fail to load.
- `format: yaml` is a mihomo field; drop that line on older Clash Premium.

## sing-box

`Singbox/*.json` are sing-box source-format rule sets (version 2, needs sing-box
1.10+). Same rules as the other formats, generated from the same `rules/*.list`.

Each service is split into a **domain-only** file and an **ip-only** companion
(`claude.json` + `claude-ip.json`). The domain file carries no `ip_cidr`, so it is
safe to use in `dns.rules` — where `ip_cidr` is a Legacy Address Filter Field,
deprecated in 1.14.0 and removed in 1.16.0. Route both in `route.rules` so
clients that connect by IP are still caught:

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

`download_detour` matters — without it the rule set is fetched over the direct
connection, which usually fails where `raw.githubusercontent.com` is blocked.

Need the binary `.srs` form instead? Compile it locally; the binaries are
deliberately not committed:

```bash
bash scripts/build-srs.sh     # -> Singbox/dist/*.srs
```

Full guide, including DNS rules, `match_response` and the `.srs` wiring:
[docs/guide/singbox.md](docs/guide/singbox.md).

## Payment (optional)

`rules/ai-payment.list` covers the checkout pages of AI subscriptions — Stripe
(`stripe.com`, `stripe.network`), PayPal, Google Pay.

It is **standalone and never merged into `ai-proxy`**. Try paying without it
first: these domains are not blocked in most regions, and a datacenter proxy IP
often makes Stripe Radar *stricter* — more 3-D Secure challenges, occasionally a
hard decline. The suffix rules also send every merchant's Stripe checkout
through the proxy, not just the AI service you are paying for.

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/ai-payment.list,PROXY
```

Put it **after** the AI rule sets and **before** any catch-all. Full caveats:
[docs/guide/payment.md](docs/guide/payment.md).

## Notes for developers

**Rules only apply to traffic that actually goes through the proxy client.**
On desktop, "system proxy" mode usually only covers browsers — `curl`, Node and
Python do **not** read the system proxy settings by default. This is the most
common reason the web app works but your SDK times out.

Two ways out:

1. **Turn on TUN / enhanced mode** (Clash Verge, mihomo, Surge all have it).
   Traffic from every process is captured, so the rules apply as expected.

2. **Set proxy environment variables in your shell:**

   ```bash
   export HTTPS_PROXY=http://127.0.0.1:7890
   export HTTP_PROXY=http://127.0.0.1:7890
   export NO_PROXY=localhost,127.0.0.1
   ```

   PowerShell:

   ```powershell
   $env:HTTPS_PROXY="http://127.0.0.1:7890"
   ```

   Use whatever port your client actually listens on. Note this proxies
   **everything**, not just the domains in these rule sets — add your internal
   hostnames to `NO_PROXY`.

**On process rules:** don't use `PROCESS-NAME` to match Claude Code or the
SDKs. Claude Code runs on Node, so `PROCESS-NAME,node` would drag every Node
process on the machine through the proxy, including local dev servers and npm
installs. Matching on domains is more precise.

**Node choice:** both providers are strict about datacenter IPs and will throw
CAPTCHAs or refuse outright. Prefer a residential node, and don't put these
rules behind load balancing — changing exit IP mid-session drops your login.

## Editing the rules

Only edit `rules/*.list`, then regenerate:

```bash
bash scripts/build.sh
```

Commit the `.list` change together with the regenerated files. CI runs
`bash scripts/build.sh --check` and fails if they are out of sync.

## Scope

Currently OpenAI, Anthropic and Apple Intelligence. More services may be added later. Intended
as a reference for developers in regions where these services aren't directly
reachable.

## Credits

- [blackmatrix7/ios_rule_script](https://github.com/blackmatrix7/ios_rule_script)
  — the source of the OpenAI rules in earlier versions of this repo. The domain
  lists are now inlined, so no external rule set is fetched.

## Disclaimer

This repository contains domain lists and configuration notes only. It does not
provide any proxy servers or circumvention service. Use it within the law where
you live.

## License

[MIT](LICENSE)

---

# 中文说明

[English](#ai-proxy-rules) | 中文

面向开发者的 OpenAI / Claude / Apple Intelligence 分流规则，覆盖 Clash（mihomo）、Shadowrocket、Surge、Loon。
只让 AI 相关的域名走代理，其余流量保持原样——不用为了跑通 `api.anthropic.com` 而开全局。

**网站：<https://ma-wenqian.github.io/ai-proxy-rules/>** —— Shadowrocket 一键安装、可直接复制的配置片段、可搜索的规则清单。

## 覆盖范围

| 服务 | 包含内容 |
| --- | --- |
| **OpenAI** | ChatGPT 网页与桌面端、`api.openai.com`、platform 控制台、Sora、登录与 Arkose 人机验证、高级语音（LiveKit） |
| **Anthropic** | Claude 网页端、`api.anthropic.com`（Claude Code / SDK）、console 控制台、Artifacts / MCP Apps 沙箱、文件上传、`clau.de` 短链、`claude.dev`、官方二级站点（`claude.app` / `claude.new` / `claude.site` / `claudepages.dev` / `claudestudio.com` / `antspace.dev`）、Anthropic 自有 IP 段（AS399358）。另有可选的登录验证码与埋点上报分段，均为共享服务，可整段删除 |
| **Apple Intelligence** | Siri / Apple Intelligence 后端（`guzzoni.apple.com`、`smoot.apple.com`、`siri` 关键字）、Private Relay（`mask*`、`apple-relay`）、定位（`ls.apple.com`）、iCloud 网关、App Store 资源。需要走支持地区（如美国）的节点；独立规则集，不包含在 `ai-proxy` 里 |
| **支付**（可选） | Stripe（`stripe.com`、`stripe.network`）、PayPal（`paypal.com`、`paypalobjects.com`）、Google Pay（`pay.google.com`）。独立规则集，**不**包含在 `ai-proxy` 里。启用前请先看 [docs/zh/guide/payment.md](docs/zh/guide/payment.md) 里的风险说明 |

每条规则都带用途注释，域名清单见 [rules/claude.list](rules/claude.list)、
[rules/openai.list](rules/openai.list) 与 [rules/apple-intelligence.list](rules/apple-intelligence.list)。

## 目录结构

```
rules/                  # 规则源文件，只手改这里
  openai.list           # 也可直接作为 RULE-SET 使用
  claude.list
  apple-intelligence.list
  ai-payment.list       # 可选，独立规则集（不并入 ai-proxy）
Clash/                  # 脚本生成（example-config.yaml、template.yaml 除外）
  ai-proxy.yaml         # OpenAI + Claude 合集，两家共用一个节点时用这个
  openai.yaml           # 仅 OpenAI
  claude.yaml           # 仅 Claude
  apple-intelligence.yaml  # 仅 Apple Intelligence（不在 ai-proxy 里）
  ai-payment.yaml       # 仅支付（可选，不在 ai-proxy 里）
  example-config.yaml   # 接入示例：rule-providers / proxy-groups / rules
  template.yaml         # 完整分流（分组 + 规则，不含节点）；说明见 docs/zh/guide/clash-verge.md
Shadowrocket/           # 脚本生成
  ai-proxy.conf         # OpenAI + Claude 合集
  openai.conf           # 仅 OpenAI
  claude.conf           # 仅 Claude
  apple-intelligence.conf  # 仅 Apple Intelligence（不在 ai-proxy 里）
  ai-payment.conf       # 仅支付（可选，不在 ai-proxy 里）
Singbox/                # 脚本生成，source 格式规则集（version 2）
  ai-proxy.json         # OpenAI + Claude 合集，纯域名（可用于 dns.rules）
  ai-proxy-ip.json      # OpenAI + Claude 合集，纯 ip_cidr（仅路由）
  openai.json           # 仅 OpenAI，纯域名
  claude.json           # 仅 Claude，纯域名（可用于 dns.rules）
  claude-ip.json        # 仅 Claude，纯 ip_cidr（仅路由）
  apple-intelligence.json     # 仅 Apple Intelligence，纯域名（不在 ai-proxy 里）
  apple-intelligence-ip.json  # 仅 Apple Intelligence，纯 ip_cidr（不在 ai-proxy 里）
  ai-payment.json       # 仅支付，纯域名（可选，不在 ai-proxy 里）
scripts/build.sh        # rules/*.list -> Clash/ + Shadowrocket/ + Singbox/
scripts/build-srs.sh    # Singbox/*.json -> Singbox/dist/*.srs（本地编译，不进版本库）
docs/                   # 网站（VitePress），发布到 GitHub Pages
```

`rules/*.list` 是 Shadowrocket、Surge、Loon、Stash 通用的 RULE-SET 文件；
`Clash/*.yaml` 是 `behavior: classical` 的 rule-provider 文件（`payload:` 列表），
合并进你现有的配置使用；`Shadowrocket/*.conf` 是独立配置，见下文；
`Singbox/*.json` 是 sing-box 的 source 格式规则集，见
[docs/zh/guide/singbox.md](docs/zh/guide/singbox.md)。

## Shadowrocket / Surge / Loon —— RULE-SET

已经有自己的配置的话，不用整份切换，把规则集加进去即可。放在 `FINAL` 之前：

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/openai.list,PROXY
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/claude.list,PROXY
```

Apple Intelligence 是独立规则集，要指向支持地区（如美国）的节点，并且放在
所有把 `apple.com` / iCloud 直连的规则**之前**：

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/apple-intelligence.list,US
```

想给 AI 单独指定节点，把 `PROXY` 换成你自己的策略组名。

## Shadowrocket —— 独立配置

**在 iOS 设备上**打开[网站](https://ma-wenqian.github.io/ai-proxy-rules/#install)点「一键安装」，
Shadowrocket 会自动跳转并导入配置（GitHub 会屏蔽 `shadowrocket://` 链接，所以一键安装放在网站上）。
也可以复制下面的地址手动添加：Shadowrocket →**配置**→ 右上角 **+** → 粘贴地址。

**OpenAI + Claude**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/ai-proxy.conf
```

**只要 OpenAI**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/openai.conf
```

**只要 Claude**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/claude.conf
```

**只要 Apple Intelligence**

```
https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Shadowrocket/apple-intelligence.conf
```

**配置里不含任何节点。** 节点在 Shadowrocket 自己的服务器列表里，`PROXY` 表示当前选中的那个，
所以照常选好节点再切到这个配置即可。最后一条 `FINAL,DIRECT` 保证除 OpenAI 和 Anthropic
之外的流量全部直连。需要全局代理时切回你原来的配置。

## Clash / mihomo

在自己的配置里加两段，完整示例见 [Clash/example-config.yaml](Clash/example-config.yaml)。

**两家共用一个节点：**

```yaml
rule-providers:
  ai-proxy:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/ai-proxy.yaml"
    path: ./ruleset/ai-proxy.yaml

rules:
  - RULE-SET,ai-proxy,AI      # AI 换成你自己的策略组名
```

**两家分开走不同节点：**

```yaml
rule-providers:
  openai:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/openai.yaml"
    path: ./ruleset/openai.yaml
  claude:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/claude.yaml"
    path: ./ruleset/claude.yaml

rules:
  - RULE-SET,openai,OpenAI
  - RULE-SET,claude,Claude
```

**Apple Intelligence**（始终单独一个 provider，指向美国节点组）：

```yaml
rule-providers:
  apple-intelligence:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/apple-intelligence.yaml"
    path: ./ruleset/apple-intelligence.yaml

rules:
  - RULE-SET,apple-intelligence,AppleIntelligence   # 放在 apple / icloud 规则之前
```

三个要点：

- `RULE-SET` 必须放在 `GEOIP,CN,DIRECT`、`MATCH` 这类兜底规则**之前**，否则永远命中不到。Apple Intelligence 还要放在 `apple` / `icloud` 直连规则之上，域名有重叠。
- 策略组名（上面的 `AI` / `OpenAI` / `Claude`）必须是 `proxy-groups` 里真实存在的名字，
  写错会导致配置加载失败。
- `format: yaml` 是 mihomo 的字段，老版本 Clash Premium 删掉该行即可。

## sing-box

`Singbox/*.json` 是 sing-box 的 source 格式规则集（version 2，需 sing-box 1.10+），
与其他格式规则完全一致，同样由 `rules/*.list` 生成。

每个服务都拆成**纯域名**和**纯 IP**两个文件（`claude.json` + `claude-ip.json`）。
域名文件不含 `ip_cidr`，所以可以直接用在 `dns.rules` 里——`ip_cidr` 在 DNS 规则中属于
Legacy Address Filter Field，1.14.0 弃用、1.16.0 移除。路由规则里两个一起引用，
这样按 IP 直连的客户端也能兜住：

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

`download_detour` 很关键——不写的话规则集会走直连下载，在 `raw.githubusercontent.com`
被墙的环境下基本拉不下来。

需要二进制的 `.srs` 形态就本地编译，产物刻意不进版本库：

```bash
bash scripts/build-srs.sh     # -> Singbox/dist/*.srs
```

`.srs` 的接入写法、版本与顺序注意事项见
[docs/zh/guide/singbox.md](docs/zh/guide/singbox.md)。

## 支付（可选）

`rules/ai-payment.list` 覆盖 AI 订阅的结账页——Stripe（`stripe.com`、`stripe.network`）、
PayPal、Google Pay。

它是**独立的，永远不会并入 `ai-proxy`**。建议先不加它试着付款：这些域名在多数地区
并没有被墙，而数据中心代理 IP 常让 Stripe Radar 风控**更严格**——更多 3DS 二次验证，
甚至直接拒付。另外后缀规则会把你所有商户的 Stripe 结账都送进代理，不只是你要付费的
那个 AI 服务。

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/ai-payment.list,PROXY
```

放在 AI 规则集**之后**、任何兜底规则**之前**。完整风险说明见
[docs/zh/guide/payment.md](docs/zh/guide/payment.md)。

## 开发者须知

**规则只对经过代理软件的流量生效。** 桌面端的「系统代理」模式通常只影响浏览器，
终端里的 `curl`、Node、Python 默认不读系统代理设置，这是「网页能开、SDK 报连接超时」的最常见原因。

两个解决办法：

1. **开 TUN / 增强模式**（Clash Verge、mihomo、Surge 都有），所有进程的流量都会被接管，
   规则自然生效。

2. **给终端设环境变量：**

   ```bash
   export HTTPS_PROXY=http://127.0.0.1:7890
   export HTTP_PROXY=http://127.0.0.1:7890
   export NO_PROXY=localhost,127.0.0.1
   ```

   PowerShell：

   ```powershell
   $env:HTTPS_PROXY="http://127.0.0.1:7890"
   ```

   端口以你的客户端实际监听端口为准。注意这是**全量**代理，不再按域名分流，
   `NO_PROXY` 里记得加上公司内网域名。

**关于进程规则**：不建议用 `PROCESS-NAME` 匹配 Claude Code 或各类 SDK。
Claude Code 跑在 Node 之上，`PROCESS-NAME,node` 会把机器上所有 Node 进程的流量都拽进代理，
包括本地开发服务器和 npm 安装。按域名分流更精确。

**节点选择**：两家对机房 IP 的风控都比较严，容易触发验证码或直接拒绝，
建议选原生住宅／家宽节点；不要用负载均衡，同一会话中途换出口 IP 会掉登录态。

## 修改规则

只改 `rules/*.list`，然后重新生成：

```bash
bash scripts/build.sh
```

`.list` 和生成出来的文件一起提交。CI 会跑 `bash scripts/build.sh --check`，
两边不一致就报错。

## 维护范围

目前只维护 OpenAI、Anthropic 和 Apple Intelligence，其他服务后续再补。本仓库可供相关地区的开发者参考。

## 致谢

- [blackmatrix7/ios_rule_script](https://github.com/blackmatrix7/ios_rule_script)
  —— 早期版本的 OpenAI 规则来源。现在域名清单已内置，不再引用外部规则集。

## 免责声明

本仓库只包含域名清单和配置说明，不提供任何代理节点或翻墙服务。
请在所在地法律法规允许的范围内使用。

## 许可证

[MIT](LICENSE)
