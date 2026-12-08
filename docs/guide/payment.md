# Payment / billing (optional)

Rules for the checkout pages of AI subscriptions — Stripe, PayPal, Google Pay.

**Try paying without this first.** These domains are not blocked in most regions, and routing payment traffic through a proxy can actively hurt:

- **Shared providers.** `stripe.com` is used by millions of merchants. A suffix rule sends *every* Stripe checkout you ever do through the proxy, not just the AI service you are paying for.
- **Fraud scoring.** Stripe Radar scores the connecting IP. A datacenter proxy IP frequently makes fraud checks stricter — more 3-D Secure challenges, occasionally a hard decline. That is the opposite of what you want from a payment rule set.
- **Bank-side blocks.** Many issuers decline foreign-IP transactions for the cardholder's protection regardless of what your proxy does.

So this set is **standalone and never merged into `ai-proxy`**. Add it only when a checkout page actually fails.

## What's covered

| Provider | Domains | Why |
| --- | --- | --- |
| **Stripe** | `stripe.com` | One suffix covers `js` (Stripe.js), `api`, `checkout`, `billing`, `hooks`, `files`, `pay`, `q`/`r` (telemetry), `m` (fingerprinting) |
| **Stripe** | `stripe.network` | Device fingerprinting lives on the `.network` TLD |
| **PayPal** | `paypal.com`, `paypalobjects.com` | Checkout flow plus the button's static assets |
| **Google Pay** | `pay.google.com` | Exact host — do not widen to `google.com` |

Apple Pay needs no entry: it loads from `apple.com`, already covered by [`apple-intelligence.list`](https://github.com/ma-wenqian/ai-proxy-rules/blob/main/rules/apple-intelligence.list).

## What's not covered

- **The issuer's 3-D Secure page** lives on the bank's own domain, which cannot be enumerated. If the 3DS redirect fails, add that bank's domain yourself.
- **reCAPTCHA / hCaptcha** inside some checkouts are shared Google / Cloudflare hosts — already present in the optional sections of `claude.list`.

## Usage

**RULE-SET** — add above `FINAL`:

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
  - RULE-SET,ai-payment,AI      # your own proxy group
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

This set has no `ip_cidr` entries, so it is safe to reference from `dns.rules` as well.

**Shadowrocket standalone** — `Shadowrocket/ai-payment.conf` works the same way as the other standalone configs.

## Ordering

Put it **after** the AI rule sets and **before** any catch-all. Payment pages are opened from an already-proxied merchant page, so the AI rules should win first; the payment set is the fallback for the assets that load from a different domain.

```
RULE-SET,...,rules/claude.list,PROXY
RULE-SET,...,rules/openai.list,PROXY
RULE-SET,...,rules/ai-payment.list,PROXY     # ← here
FINAL,DIRECT
```
