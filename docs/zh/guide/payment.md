# 支付 / 结账（可选）

AI 订阅结账页用到的规则——Stripe、PayPal、Google Pay。

**先试着不加这份规则去付款。** 这些域名在多数地区并没有被墙，而把支付流量塞进代理反而可能帮倒忙：

- **通用服务商。** `stripe.com` 被几百万商户共用。一条后缀规则会把你**所有** Stripe 结账都送进代理，而不只是你要付费的那个 AI 服务。
- **风控评分。** Stripe Radar 会对接入 IP 打分。数据中心代理 IP 经常让风控更严格——更多 3DS 二次验证，甚至直接拒付。这跟"加规则是为了付款更顺"的初衷正好相反。
- **银行侧拦截。** 很多发卡行会出于保护持卡人的目的直接拒绝境外 IP 的交易，这跟你的代理怎么配无关。

所以这份规则集是**独立**的，**永远不会并入 `ai-proxy`**。只有当结账页确实打不开时才加。

## 覆盖范围

| 服务商 | 域名 | 用途 |
| --- | --- | --- |
| **Stripe** | `stripe.com` | 一个后缀覆盖 `js`（Stripe.js）、`api`、`checkout`、`billing`、`hooks`、`files`、`pay`、`q`/`r`（埋点）、`m`（设备指纹） |
| **Stripe** | `stripe.network` | 设备指纹在 `.network` 这个 TLD 上 |
| **PayPal** | `paypal.com`、`paypalobjects.com` | 结账流程，以及按钮的静态资源 |
| **Google Pay** | `pay.google.com` | 只匹配这个主机，不要放大成 `google.com` |

Apple Pay 不需要单独加：它从 `apple.com` 加载，[`apple-intelligence.list`](https://github.com/ma-wenqian/ai-proxy-rules/blob/main/rules/apple-intelligence.list) 已经覆盖。

## 没有覆盖的

- **发卡行的 3DS 页面**在银行自己的域名上，无法穷举。如果 3DS 跳转失败，自行添加对应银行的域名。
- **部分结账流程里的 reCAPTCHA / hCaptcha** 是 Google / Cloudflare 的共享主机——`claude.list` 的可选段里已经有了。

## 用法

**RULE-SET** —— 放在 `FINAL` 之前：

```
RULE-SET,https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/rules/ai-payment.list,PROXY
```

**Clash / mihomo**

```yaml
rule-providers:
  ai-payment:
    type: http
    behavior: classical
    format: yaml
    interval: 86400
    url: "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Clash/ai-payment.yaml"
    path: ./ruleset/ai-payment.yaml

rules:
  - RULE-SET,ai-payment,AI      # AI 换成你自己的策略组
```

**sing-box**

```json
{
  "route": {
    "rule_set": [
      {
        "tag": "ai-payment",
        "type": "remote",
        "format": "source",
        "url": "https://raw.githubusercontent.com/ma-wenqian/ai-proxy-rules/main/Singbox/ai-payment.json",
        "download_detour": "proxy",
        "update_interval": "1d"
      }
    ],
    "rules": [
      { "rule_set": ["ai-payment"], "outbound": "proxy" }
    ]
  }
}
```

这份规则集里没有 `ip_cidr`，所以在 `dns.rules` 里引用也是安全的。

**Shadowrocket 独立配置** —— `Shadowrocket/ai-payment.conf`，用法与其他独立配置一致。

## 顺序

放在 AI 规则集**之后**、任何兜底规则**之前**。结账页是从已经走代理的商户页面打开的，所以 AI 规则应该先命中；支付规则集是用来兜住那些从别的域名加载的资源。

```
RULE-SET,...,rules/claude.list,PROXY
RULE-SET,...,rules/openai.list,PROXY
RULE-SET,...,rules/ai-payment.list,PROXY     # ← 放这里
FINAL,DIRECT
```
