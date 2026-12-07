# sing-box

sing-box takes the same rules in two shapes:

| Format | File | Loaded as | Notes |
| --- | --- | --- | --- |
| **source** | `Singbox/*.json` | `"format": "source"` | Plain JSON, reviewable, diffable. **Shipped in this repo.** |
| **binary** | `*.srs` | `"format": "binary"` | Compiled from the JSON. Smaller and faster to load, but opaque. **Not shipped** — build it yourself. |

Both carry exactly the same rules. `Singbox/*.json` is generated from `rules/*.list` by `scripts/build.sh`, alongside `Clash/` and `Shadowrocket/`.

## Source JSON (recommended)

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

Route OpenAI and Claude separately:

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

Apple Intelligence is its own set — point it at a US outbound, and put it **above** any `apple` / `icloud` rule:

```json
{ "rule_set": ["apple-intelligence"], "outbound": "US" }
```

## Binary `.srs`

The `.srs` files are deliberately **not** committed. They are binary, cannot be reviewed in a diff, and recompiling with a different sing-box version produces different bytes — which would make `scripts/build.sh --check` meaningless and bloat git history.

Compile them locally:

```bash
bash scripts/build-srs.sh
# -> Singbox/dist/ai-proxy.srs, claude.srs, openai.srs, apple-intelligence.srs
```

The script just wraps the CLI, so you can also do it by hand:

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

Domain entries are grouped into one `domain` / `domain_suffix` / `domain_keyword` / `ip_cidr` array each. sing-box matches a rule set when **any** rule inside matches, so grouping keeps the semantics identical while staying readable.

Validate a config before restarting:

```bash
sing-box check -c config.json
```
