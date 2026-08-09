#!/usr/bin/env bash
set -uo pipefail

# ====================================================================
#  scaffold-new-project.sh — Legt OpenCode-Projektstruktur an
#
#  Erzeugt in einem Zielverzeichnis:
#    - opencode.jsonc    (Projekt-Config)
#    - AGENTS.md         (KI-Instruktionen)
#    - .opencode/
#        agents/
#        commands/
#        skills/
#
#  Usage: ./scaffold-new-project.sh <pfad/zum/repo>
# ====================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

say()   { echo -e "${GREEN}==>${NC} $1"; }
warn()  { echo -e "${YELLOW}WRN${NC} $1"; }
err()   { echo -e "${RED}ERR${NC} $1"; }
info()  { echo -e "    $1"; }

usage() {
    echo "Usage: $0 <pfad/zum/repo>"
    exit 1
}

# -------------------------------------------------------------------
#  Argument prüfen
# -------------------------------------------------------------------
TARGET="${1:-}"

if [ -z "$TARGET" ]; then
    err "Kein Zielverzeichnis angegeben."
    usage
fi

if [ ! -d "$TARGET" ]; then
    say "Zielverzeichnis existiert nicht — wird angelegt: $TARGET"
    mkdir -p "$TARGET"
fi

TARGET="$(realpath "$TARGET")"

# -------------------------------------------------------------------
#  Verzeichnisse anlegen
# -------------------------------------------------------------------
say "Lege .opencode/-Struktur an …"

mkdir -p "$TARGET/.opencode/agents"
mkdir -p "$TARGET/.opencode/commands"
mkdir -p "$TARGET/.opencode/skills"
mkdir -p "$TARGET/.opencode/tools"
mkdir -p "$TARGET/.opencode/plugins"
mkdir -p "$TARGET/.opencode/tui"

touch "$TARGET/.opencode/agents/.gitkeep"
touch "$TARGET/.opencode/commands/.gitkeep"
touch "$TARGET/.opencode/skills/.gitkeep"
touch "$TARGET/.opencode/tools/.gitkeep"
touch "$TARGET/.opencode/plugins/.gitkeep"
touch "$TARGET/.opencode/tui/.gitkeep"

info ".opencode/agents/    + .gitkeep"
info ".opencode/commands/  + .gitkeep"
info ".opencode/skills/    + .gitkeep"
info ".opencode/tools/     + .gitkeep"
info ".opencode/plugins/   + .gitkeep"
info ".opencode/tui/       + .gitkeep"

# -------------------------------------------------------------------
#  opencode.jsonc
# -------------------------------------------------------------------
say "Erstelle opencode.jsonc …"

if [ -f "$TARGET/opencode.jsonc" ] || [ -f "$TARGET/opencode.json" ]; then
    warn "opencode.json(c) existiert bereits — überspringe."
else
    cat > "$TARGET/opencode.jsonc" << 'JSONC'
{
  "$schema": "https://opencode.ai/config.json",
  // ============================================================
  //  Projekt-spezifische OpenCode-Konfiguration
  //
  //  Überschreibt/addiert Einstellungen zur globalen Config.
  //  Docs: https://opencode.ai/docs/config/
  // ============================================================

  // "model": "anthropic/claude-sonnet-4-5",
  // "instructions": ["AGENTS.md"]
}
JSONC
    info "opencode.jsonc"
fi

# -------------------------------------------------------------------
#  AGENTS.md
# -------------------------------------------------------------------
say "Erstelle AGENTS.md …"

if [ -f "$TARGET/AGENTS.md" ]; then
    warn "AGENTS.md existiert bereits — überspringe."
else
    cat > "$TARGET/AGENTS.md" << 'MARKDOWN'
# Projekt-Anweisungen

Diese Datei enthält projektweite Anweisungen für KI-Agenten (OpenCode,
Claude Code, Cursor, GitHub Copilot u.a.).

## Konventionen

- Sprache: <Sprache, z.B. Deutsch>
- Formatierung: <z.B. Prettier>
- Testing: <z.B. vitest, pytest>

## Regeln

- <Regel 1>
- <Regel 2>
MARKDOWN
    info "AGENTS.md"
fi

# -------------------------------------------------------------------
#  Abschluss
# -------------------------------------------------------------------
echo ""
say "Fertig. Scaffold angelegt in ${BOLD}$TARGET${NC}:"
echo ""
echo "  ├── AGENTS.md"
echo "  ├── opencode.jsonc"
echo "  └── .opencode/"
echo "      ├── agents/"
echo "      ├── commands/"
echo "      ├── skills/"
echo "      ├── tools/"
echo "      ├── plugins/"
echo "      └── tui/"
echo ""
info "Passe AGENTS.md und opencode.jsonc an dein Projekt an."
info "Wenn dein Projekt node_modules oder .opencode/node_modules"
info "ignorieren soll, füge ein .gitignore hinzu:"
info "  echo 'node_modules/' >> $TARGET/.gitignore"
