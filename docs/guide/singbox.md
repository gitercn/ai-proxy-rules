# sing-box

## Two formats

| Format | File | Loaded as | Notes |
| --- | --- | --- | --- |
| **source** | `Singbox/*.json` | `"format": "source"` | Plain JSON, reviewable, diffable. **Shipped in this repo.** |
| **binary** | `*.srs` | `"format": "binary"` | Compiled from the JSON. Smaller and faster to load, but opaque. **Not shipped** — build it yourself. |

Both carry the same rules. `Singbox/*.json` is generated from `rules/*.list` by `scripts/build.sh`, alongside `Clash/` and `Shadowrocket/`.

## Files

Each service comes as a **domain-only** file plus an **ip-only** companion:

| File | Entries | Contents | Safe in `dns.rules`? |
| --- | --- | --- | --- |
| `openai.json` | 15 | domains | ✅ |
| `claude.json` | 41 | domains | ✅ |
| `claude-ip.json` | 2 | `160.79.104.0/21`, `2607:6bc0::/32` | ❌ route only |
| `apple-intelligence.json` | 25 | domains | ✅ |
| `apple-intelligence-ip.json` | 1 | `17.0.0.0/8` | ❌ route only |
| `ai-proxy.json` | 56 | OpenAI + Claude domains | ✅ |
| `ai-proxy-ip.json` | 2 | Claude's IP ranges | ❌ route only |

`openai.list` has no `IP-CIDR` entries, so there is no `openai-ip.json`.

## Why the split

`ip_cidr` is a **Legacy Address Filter Field** in DNS rules. sing-box 1.14.0 deprecated it and 1.16.0 removes it, and a rule set that contains *only* `ip_cidr` items is **rejected at startup** when referenced from `dns.rules` without `match_response`.

Splitting keeps the domain file free of that field, so the same file works in both places without tripping the check.

**Route rules are not affected by any of this.** If you only route traffic, `ip_cidr` works fine there — the split just means you now reference two sets instead of one.

## Route rules (the usual case)

Reference the domain file **and** its ip companion, so clients that connect by IP instead of by domain are still caught:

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

Route OpenAI and Claude separately:

```json
"rules": [
  { "rule_set": ["openai"], "outbound": "OpenAI" },
  { "rule_set": ["claude", "claude-ip"], "outbound": "Claude" }
]
```

Apple Intelligence goes to a US outbound, **above** any `apple` / `icloud` rule:

```json
{ "rule_set": ["apple-intelligence", "apple-intelligence-ip"], "outbound": "US" }
```

## DNS rules

Use **only** the domain file here — never the `-ip` one:

```json
{
  "dns": {
    "rules": [
      { "rule_set": ["ai-proxy"], "action": "route", "server": "remote" }
    ]
  }
}
```

If you genuinely need IP-based matching inside DNS, don't point a DNS rule at `ai-proxy-ip.json` directly. Use the 1.14 response-matching form instead — evaluate first, then match the answer:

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

Without `match_response`, the `-ip` set is matched against the *query* rather than the *answer*, which is the deprecated behaviour.

## Binary `.srs`

The `.srs` files are deliberately **not** committed. They are binary, cannot be reviewed in a diff, and recompiling with a different sing-box version produces different bytes — which would make `scripts/build.sh --check` meaningless and bloat git history.

```bash
bash scripts/build-srs.sh
# -> Singbox/dist/*.srs  (both the domain and the -ip files)
```

Or by hand:

```bash
sing-box rule-set compile --output claude.srs Singbox/claude.json
```

Then either point at a local file:

```json
{
  "tag": "claude",
  "type": "local",
  "format": "binary",
  "path": "/etc/sing-box/claude.srs"
}
```

…or host the `.srs` yourself (a GitHub Release asset works) and use `"type": "remote"` with `"format": "binary"`.

## Three things to watch

- **Minimum version.** The generated JSON uses rule-set `version: 2`, which needs **sing-box 1.10.0 or newer**. On 1.8 / 1.9, change `"version": 2` to `"version": 1` after generating — everything else is identical.
- **`download_detour`.** Without it the rule set is fetched over the direct connection, which usually fails in regions where `raw.githubusercontent.com` is blocked. Point it at the same outbound you route AI traffic to.
- **Rule order.** A `rule_set` rule has to sit **before** catch-alls like `{"geoip": ["cn"], "outbound": "direct"}` or `"final": "direct"`, otherwise it is never reached.

## What gets dropped

`no-resolve` in `rules/*.list` has no sing-box equivalent and is omitted. It does not change behaviour: sing-box only matches `ip_cidr` when the destination is already an IP, so it never triggers a DNS lookup on its own.

Domain entries are grouped into one `domain` / `domain_suffix` / `domain_keyword` array each. sing-box matches a rule set when **any** rule inside matches, so grouping keeps the semantics identical while staying readable.

Validate a config before restarting:

```bash
sing-box check -c config.json
```
