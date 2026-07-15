#!/usr/bin/env bash
# PLANiT MCP — Claude Code installer (self-verifying)
#
#   curl -fsSL https://raw.githubusercontent.com/PLANiT-Institute/mcp/main/install.sh | bash
#
# What it does:
#   1. checks the MCP endpoint is actually alive (real JSON-RPC call)
#   2. registers it in Claude Code at user scope (all projects on this machine)
#   3. verifies Claude Code reports it as Connected
#   4. prints the (manual, non-automatable) steps for claude.ai / Desktop
set -euo pipefail

URL="https://planit.institute/mcp"
ok()   { printf "  \033[32m✓\033[0m %s\n" "$1"; }
warn() { printf "  \033[33m⚠\033[0m %s\n" "$1"; }
fail() { printf "  \033[31m✗\033[0m %s\n" "$1"; exit 1; }

echo "── PLANiT MCP installer ─────────────────────────────"

# 1 ── endpoint actually answers MCP JSON-RPC?
if curl -sf -X POST "$URL" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -d '{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"installer","version":"1.0"}}}' \
    | grep -q '"planit-institute"'; then
  ok "endpoint alive: $URL"
else
  fail "endpoint not responding: $URL — check your network, or contact contact@planit.institute"
fi

# 2 ── Claude Code registration (user scope = every project on this machine)
if command -v claude >/dev/null 2>&1; then
  claude mcp remove --scope user planit >/dev/null 2>&1 || true
  claude mcp add --transport http --scope user planit "$URL" >/dev/null
  ok "Claude Code: registered at user scope"

  # 3 ── verify Claude Code can actually connect
  if claude mcp list 2>/dev/null | grep -E 'planit:.*Connected' >/dev/null; then
    ok "Claude Code: connection verified — usable in ALL projects, ALL sessions"
  else
    warn "registered, but 'claude mcp list' did not confirm the connection."
    warn "run 'claude mcp list' yourself; if it shows ✗, re-run this script."
  fi
else
  warn "Claude Code CLI not found — skipped. (Install: https://claude.com/claude-code)"
fi

# 4 ── claude.ai / Desktop app: cannot be automated, print exact steps
cat <<'EOF'

── claude.ai / Claude Desktop 앱 (수동 1회 — 자동화 불가) ──────
  이 부분은 Anthropic이 API를 제공하지 않아 스크립트로 할 수 없습니다.
  한 번만 하면 그 계정의 모든 챗(웹+데스크톱)에 영구 적용됩니다.

  1. claude.ai → Settings → Connectors  (Customize로 이동 안내가 나오면 따라가기)
  2. 우상단  Add ▾  →  Add custom connector
     ※ 커넥터 '검색'으로는 절대 안 나옵니다 — URL 직접 입력만 됩니다
  3. Name: PLANiT   /   URL: https://planit.institute/mcp   → Add
  4. Desktop 앱 사용 시 완전 재시작(⌘Q) 후 '새 챗'에서 사용
     ※ 기존에 열려 있던 챗에는 자동으로 붙지 않습니다
     ※ claude_desktop_config.json 에는 넣지 마세요 (계정 커넥터로 충분)

  테스트: 새 챗에서 → "PLANiT 섹터 목록 보여줘"
──────────────────────────────────────────────────────────────
EOF

echo "done."
