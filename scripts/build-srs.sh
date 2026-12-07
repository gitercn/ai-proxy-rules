#!/usr/bin/env bash
# Compile Singbox/*.json (source format) into binary .srs rule sets.
# 把 Singbox/*.json（source 格式）编译成二进制的 .srs 规则集。
#
#   bash scripts/build-srs.sh
#
# The .srs files land in Singbox/dist/ and are git-ignored on purpose:
# they are binary, cannot be diffed or reviewed, and recompiling with a
# different sing-box version produces different bytes — which would make the
# `build.sh --check` guarantee meaningless. Host them yourself, or attach them
# to a GitHub Release, and point sing-box at them with "format": "binary".
#
# .srs 产物放在 Singbox/dist/，并刻意不进版本库：二进制无法 diff/review，
# 且换个 sing-box 版本重编译字节就不同，会让 build.sh --check 的校验失去意义。
# 自行托管或挂到 GitHub Release，再让 sing-box 用 "format": "binary" 拉取。
#
# Requires the sing-box CLI — https://sing-box.sagernet.org/installation/
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v sing-box >/dev/null 2>&1; then
  cat >&2 <<'EOF'
sing-box not found in PATH.
Install it first: https://sing-box.sagernet.org/installation/

  macOS (Homebrew):  brew install sing-box
  Windows (Scoop):   scoop install sing-box
  Windows (winget):  winget install SagerNet.sing-box

未在 PATH 中找到 sing-box，请先安装后重试。
EOF
  exit 1
fi

version=$(sing-box version 2>/dev/null | head -n1 || true)
echo "using: ${version:-sing-box (version unknown)}"

mkdir -p Singbox/dist

for f in Singbox/*.json; do
  name=$(basename "${f%.json}")
  out="Singbox/dist/${name}.srs"
  printf '  %-34s -> %s\n' "$f" "$out"
  sing-box rule-set compile --output "$out" "$f"
done

echo
echo "done. output: Singbox/dist/*.srs"
ls -lh Singbox/dist
