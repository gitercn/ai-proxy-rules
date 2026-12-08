# What's covered

| Service | What's included |
| --- | --- |
| **OpenAI** | ChatGPT web & desktop, `api.openai.com`, platform console, Sora, login + Arkose CAPTCHA, advanced voice (LiveKit) |
| **Anthropic** | Claude web app, `api.anthropic.com` (Claude Code / SDKs), console, Artifacts / MCP Apps sandboxes, file uploads, `clau.de` short links, `claude.dev`, official sub-sites (`claude.app` / `claude.new` / `claude.site` / `claudepages.dev` / `claudestudio.com` / `antspace.dev`), Anthropic IP blocks (AS399358). Optional sections cover login CAPTCHA (Cloudflare Turnstile, hCaptcha, Arkose, Sift, Persona) and telemetry (Statsig, Sentry, Datadog, Segment, Intercom…) — shared services, each section is deletable |
| **Apple Intelligence** | Siri / Apple Intelligence backend (`guzzoni.apple.com`, `smoot.apple.com`, `siri` keyword), Private Relay (`mask*`, `apple-relay`), location (`ls.apple.com`), iCloud gateway, App Store assets. Needs a node in a supported region (e.g. US). Standalone — not part of `ai-proxy` |
| **Payment** (optional) | Stripe (`stripe.com`, `stripe.network`), PayPal (`paypal.com`, `paypalobjects.com`), Google Pay (`pay.google.com`). Standalone — **not** part of `ai-proxy`. Read the caveats in [payment](./payment) before enabling it |

Every entry is commented with what it's for — see [rules/claude.list](https://github.com/ma-wenqian/ai-proxy-rules/blob/main/rules/claude.list), [rules/openai.list](https://github.com/ma-wenqian/ai-proxy-rules/blob/main/rules/openai.list) and [rules/apple-intelligence.list](https://github.com/ma-wenqian/ai-proxy-rules/blob/main/rules/apple-intelligence.list), or search them on the [home page](/#rules).

## Repository layout

```
rules/                  # source of truth, edited by hand
  openai.list           # also usable directly as a RULE-SET
  claude.list
  apple-intelligence.list
  ai-payment.list       # optional, standalone
Clash/                  # generated, except example-config.yaml
  ai-proxy.yaml         # OpenAI + Claude, one node for both
  openai.yaml           # OpenAI only
  claude.yaml           # Claude only
  apple-intelligence.yaml  # Apple Intelligence only (not in ai-proxy)
  ai-payment.yaml       # Payment only (optional, not in ai-proxy)
  example-config.yaml   # how to wire it up: rule-providers / proxy-groups / rules
Shadowrocket/           # generated
  ai-proxy.conf         # OpenAI + Claude
  openai.conf           # OpenAI only
  claude.conf           # Claude only
  apple-intelligence.conf  # Apple Intelligence only (not in ai-proxy)
  ai-payment.conf       # Payment only (optional, not in ai-proxy)
Singbox/                # generated, sing-box source-format rule sets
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
docs/                   # this website (VitePress)
```

`rules/*.list` are RULE-SET files for Shadowrocket, Surge, Loon and Stash. `Clash/*.yaml` are `behavior: classical` rule-provider files. `Shadowrocket/*.conf` are standalone configs. `Singbox/*.json` are sing-box source-format rule sets — see [sing-box](./singbox).

## Scope

Currently OpenAI, Anthropic and Apple Intelligence. More services may be added later. Intended as a reference for developers in regions where these services aren't directly reachable.

## Credits

[blackmatrix7/ios_rule_script](https://github.com/blackmatrix7/ios_rule_script) — the source of the OpenAI rules in earlier versions of this repo. The domain lists are now inlined, so no external rule set is fetched.
