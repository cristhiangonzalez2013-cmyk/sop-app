#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────
#  SOP App — Install & Local Dev Setup
# ─────────────────────────────────────────────

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${CYAN}[info]${NC}  $*"; }
success() { echo -e "${GREEN}[ok]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[warn]${NC}  $*"; }
error()   { echo -e "${RED}[error]${NC} $*" >&2; exit 1; }

echo ""
echo -e "${BOLD}SOP App — Setup${NC}"
echo "─────────────────────────────────────────"
echo ""

# ── 1. Verify we're in the right directory ──
if [[ ! -f "index.html" ]]; then
  error "index.html not found. Run this script from the sop-app root directory."
fi
success "Project root detected"

# ── 2. Detect an HTTP server ──
SERVER=""
PORT=8080

detect_server() {
  if command -v python3 &>/dev/null; then
    SERVER="python3"
  elif command -v python &>/dev/null && python -c "import http.server" 2>/dev/null; then
    SERVER="python"
  elif command -v npx &>/dev/null; then
    SERVER="npx"
  elif command -v php &>/dev/null; then
    SERVER="php"
  fi
}

detect_server

if [[ -z "$SERVER" ]]; then
  warn "No local HTTP server found (python3 / python / npx / php)."
  warn "Install one of the above to serve the app locally."
  echo ""
  echo -e "  ${BOLD}Alternatively, open index.html directly in your browser:${NC}"
  echo -e "  ${CYAN}open index.html${NC}   (macOS)"
  echo -e "  ${CYAN}xdg-open index.html${NC}  (Linux)"
  echo ""
  exit 0
fi

success "HTTP server detected: $SERVER"

# ── 3. Pick an available port ──
if command -v lsof &>/dev/null && lsof -Pi ":$PORT" -sTCP:LISTEN -t &>/dev/null; then
  PORT=8081
fi
if command -v lsof &>/dev/null && lsof -Pi ":$PORT" -sTCP:LISTEN -t &>/dev/null; then
  PORT=3000
fi

echo ""
info "Starting local server on port ${PORT}…"
info "Open ${CYAN}http://localhost:${PORT}${NC} in your browser."
info "Press ${BOLD}Ctrl+C${NC} to stop."
echo ""

# ── 4. Launch server ──
case "$SERVER" in
  python3)
    exec python3 -m http.server "$PORT"
    ;;
  python)
    exec python -m http.server "$PORT"
    ;;
  npx)
    exec npx --yes serve . -l "$PORT"
    ;;
  php)
    exec php -S "localhost:${PORT}"
    ;;
esac
