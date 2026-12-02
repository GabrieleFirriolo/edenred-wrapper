#!/bin/bash
# Setup per Claude Desktop su Mac (uso quotidiano dalla chat).
# Uso: ./setup-desktop.sh [https://indirizzo-portale]
set -euo pipefail
cd "$(dirname "$0")"
DIR="$(pwd)"

case "$DIR" in
  "$HOME/Desktop"*|"$HOME/Documents"*|"$HOME/Downloads"*)
    echo "Attenzione: meglio una cartella come ~/edenred-wrapper (macOS limita Scrivania/Documenti/Download)." ;;
esac

# Python 3.11+
PY=""
for c in python3.13 python3.12 python3.11 python3.14 python3; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null; then
    PY="$c"; break
  fi
done
[ -n "$PY" ] || { echo "Serve Python 3.11+: installa Homebrew (https://brew.sh) e poi: brew install python@3.12"; exit 1; }

echo "1/4 Ambiente Python ($PY)"
[ -x .venv/bin/python ] || "$PY" -m venv .venv
.venv/bin/python -m pip install -q -r requirements.txt

echo "2/4 Browser Chromium"
.venv/bin/python -m playwright install chromium

echo "3/4 config.env"
[ -f config.env ] || cp config.example.env config.env
chmod 600 config.env
URL="${1:-}"
if [ -z "$URL" ] && ! grep -qE '^PORTAL_URL=https://' config.env; then
  read -rp "Indirizzo del Portale Clienti Edenred (copialo dalla barra, https://...): " URL
fi
if [ -n "$URL" ]; then
  .venv/bin/python -I - "$URL" <<'EOF'
import re, sys
from pathlib import Path
url = sys.argv[1].split("?")[0].strip()
if not url.startswith("https://"):
    sys.exit("L'indirizzo deve iniziare con https://")
p = Path("config.env")
p.write_text(re.sub(r"(?m)^PORTAL_URL=.*$", lambda _: "PORTAL_URL=" + url, p.read_text()))
EOF
fi

echo "4/4 Collegamento a Claude Desktop"
.venv/bin/python -I - "$HOME/Library/Application Support/Claude/claude_desktop_config.json" "$DIR" <<'EOF'
import json, shutil, sys, time
from pathlib import Path
cfg, root = Path(sys.argv[1]), sys.argv[2]
data = {}
if cfg.exists():
    shutil.copy2(cfg, cfg.with_name(f"{cfg.name}.bak-{time.strftime('%Y%m%d-%H%M%S')}"))
    data = json.loads(cfg.read_text() or "{}")
cfg.parent.mkdir(parents=True, exist_ok=True)
data.setdefault("mcpServers", {})["edenred"] = {
    "command": f"{root}/.venv/bin/python",
    "args": [f"{root}/gateway/gateway.py", "serve"],
}
cfg.write_text(json.dumps(data, indent=2) + "\n")
EOF

pbcopy < desktop/istruzioni-progetto.md 2>/dev/null || true
cat <<'EOF'

Fatto. Ora:
  1. Chiudi Claude Desktop con Cmd+Q e riaprilo.
  2. Crea un Progetto "Buoni pasto" e incolla come istruzioni il testo già copiato negli appunti
     (è in desktop/istruzioni-progetto.md).
  3. Nel Progetto scrivi "apri il portale Edenred" e fai login (con OTP) nella finestra che si apre.
EOF
