#!/usr/bin/env bash
set -uo pipefail

# ====================================================================
#  install-environment.sh — OpenCode-Environment Installer
#
#  Installiert dieses Repo nach ~/.opencode-env/ und verlinkt
#  die Konfiguration global (~/.config/opencode/opencode.jsonc).
#
#  Abhängigkeiten: git, npm (für MCP-Server)
# ====================================================================

ENV_DIR="${OPENCODE_ENV_DIR:-$HOME/.opencode-env}"
GLOBAL_CONFIG_DIR="$HOME/.config/opencode"
REPO_URL="https://github.com/widepatch/OpenCode-Environment.git"
ENV_UPDATED=false

CONFIG_SRC="$ENV_DIR/opencode.jsonc"
CONFIG_DST="$GLOBAL_CONFIG_DIR/opencode.jsonc"
CONFIG_NEW="$GLOBAL_CONFIG_DIR/opencode.jsonc.new"

TUI_SRC="$ENV_DIR/tui.json"
TUI_DST="$GLOBAL_CONFIG_DIR/tui.json"
TUI_NEW="$GLOBAL_CONFIG_DIR/tui.json.new"

# -------------------------------------------------------------------
#  Farben
# -------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

say()   { echo -e "${GREEN}==>${NC} $1"; }
warn()  { echo -e "${YELLOW}WRN${NC} $1"; }
err()   { echo -e "${RED}ERR${NC} $1"; }
info()  { echo -e "    $1"; }

# -------------------------------------------------------------------
#  Interaktive Hilfsfunktion
# -------------------------------------------------------------------
confirm() {
    local prompt="$1"
    local default="$2"
    local answer

    if [ "$default" = "y" ]; then
        read -r -p "$prompt [J/n] " answer
        answer="${answer:-j}"
    else
        read -r -p "$prompt [j/N] " answer
        answer="${answer:-n}"
    fi

    case "$(echo "$answer" | tr '[:upper:]' '[:lower:]')" in
        j|ja|y|yes) return 0 ;;
        *)          return 1 ;;
    esac
}

# -------------------------------------------------------------------
#  0. Dependencies prüfen
# -------------------------------------------------------------------
check_dependencies() {
    local missing=false

    if ! command -v git &>/dev/null; then
        err "git ist nicht installiert. Bitte installiere git: https://git-scm.com"
        missing=true
    fi

    if ! command -v npm &>/dev/null; then
        err "npm ist nicht installiert. Bitte installiere Node.js: https://nodejs.org"
        missing=true
    fi

    if $missing; then
        exit 1
    fi
}

# -------------------------------------------------------------------
#  1. Environment-Repo clonen / updaten
# -------------------------------------------------------------------
clone_or_update_env() {
    if [ -d "$ENV_DIR/.git" ]; then
        say "Environment existiert bereits: $ENV_DIR"
        if confirm "Update ausführen?" "y"; then
            local old_head
            old_head="$(git -C "$ENV_DIR" rev-parse HEAD 2>/dev/null || echo "")"

            echo ""
            say "Führe git pull aus…"
            if git -C "$ENV_DIR" pull --ff-only; then
                ENV_UPDATED=true
                echo "$old_head" > /tmp/opencode-env-old-head
                git -C "$ENV_DIR" rev-parse HEAD > /tmp/opencode-env-new-head
            else
                warn "git pull fehlgeschlagen — überspringe Update."
            fi
        else
            say "Update übersprungen."
        fi
    else
        say "Clone $REPO_URL → $ENV_DIR"
        git clone "$REPO_URL" "$ENV_DIR"
        ENV_UPDATED=true
    fi
}

# -------------------------------------------------------------------
#  2. Submodule + npm install
# -------------------------------------------------------------------
install_dependencies() {
    say "Initialisiere Submodule…"
    git -C "$ENV_DIR" submodule update --init --recursive

    local mcp_base="$ENV_DIR/.opencode/mcp/mcp"
    if [ -d "$mcp_base" ]; then
        for mcp_dir in "$mcp_base"/*/; do
            [ -d "$mcp_dir" ] || continue
            if [ -f "$mcp_dir/package.json" ]; then
                say "npm install in $(basename "$mcp_dir")"
                (cd "$mcp_dir" && npm install --production 2>&1 | sed 's/^/    /') || \
                    warn "npm install fehlgeschlagen in $(basename "$mcp_dir")"
            fi
        done
    fi

    if [ -f "$ENV_DIR/.opencode/package.json" ]; then
        say "npm install in .opencode/"
        (cd "$ENV_DIR/.opencode" && npm install 2>&1 | sed 's/^/    /') || \
            warn "npm install fehlgeschlagen in .opencode/"
    fi
}

# -------------------------------------------------------------------
#  3. Changelog generieren (aus Git-Log der Config-Datei)
# -------------------------------------------------------------------
generate_changelog() {
    local old_head new_head
    old_head="$(cat /tmp/opencode-env-old-head 2>/dev/null || echo "")"
    new_head="$(cat /tmp/opencode-env-new-head 2>/dev/null || echo "")"

    {
        echo "// ================================================================"
        echo "//  CHANGELOG — Änderungen an opencode.jsonc"
        echo "//  Generiert: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "//"
        echo "//  Zum Vergleichen mit deiner aktuellen Config:"
        echo "//    diff ~/.config/opencode/opencode.jsonc ~/.config/opencode/opencode.jsonc.new"
        echo "//"

        if [ -n "$old_head" ] && [ -n "$new_head" ] && [ "$old_head" != "$new_head" ]; then
            local log
            log="$(git -C "$ENV_DIR" log --oneline --no-decorate "$old_head..$new_head" -- "opencode.jsonc" 2>/dev/null || true)"
            if [ -n "$log" ]; then
                echo "//  Commits die diese Config-Datei betreffen:"
                echo "$log" | while IFS= read -r line; do
                    echo "//    $line"
                done
            else
                echo "//  (Keine direkten Änderungen an der Config-Datei in diesem Update)"
            fi
        else
            echo "//  (Frische Installation — kein Changelog verfügbar)"
        fi

        echo "// ================================================================"
        echo ""
    }
}

# -------------------------------------------------------------------
#  3b. Neue Config als .new ablegen (alte Config bleibt erhalten)
# -------------------------------------------------------------------
save_config_as_new() {
    say "Lege neue Config als ${BOLD}$(basename "$CONFIG_NEW")${NC} ab (alte Config bleibt unverändert)."

    {
        generate_changelog
        cat "$CONFIG_SRC"
    } > "$CONFIG_NEW"

    info "Vergleiche alte und neue Config mit:"
    info "  diff $CONFIG_DST $CONFIG_NEW"
    info "Bei Gefallen manuell ersetzen:"
    info "  cp $CONFIG_NEW $CONFIG_DST"
}

# -------------------------------------------------------------------
#  4. Symlink für globale Config erstellen / verwalten
# -------------------------------------------------------------------
setup_config_symlink() {
    mkdir -p "$GLOBAL_CONFIG_DIR"

    if [ -e "$CONFIG_DST" ] || [ -L "$CONFIG_DST" ]; then
        say "Config existiert bereits: $CONFIG_DST"

        if confirm "Alte Config behalten? (Neue Config wird als .new abgelegt)" "n"; then
            save_config_as_new
        else
            if confirm "Bestehenden Symlink/Datei mit neuer Config überschreiben?" "y"; then
                say "Überschreibe $CONFIG_DST"
                ln -sf "$CONFIG_SRC" "$CONFIG_DST"
            else
                echo ""
                err "Abbruch durch Benutzer."
                echo ""
                info "Ohne Symlink kann OpenCode die globale Config nicht laden."
                info "Ein Symlink ist wie eine Verknüpfung:"
                info "  $CONFIG_DST"
                info "    → zeigt auf →"
                info "  $CONFIG_SRC"
                info "OpenCode liest $CONFIG_DST,"
                info "landet aber transparent in der Environment-Konfiguration."
                info ""
                info "Alternativ kannst du die Config manuell einrichten:"
                info "  ln -sf $CONFIG_SRC $CONFIG_DST"
                info "Oder die Datei kopieren:"
                info "  cp $CONFIG_SRC $CONFIG_DST"
                exit 1
            fi
        fi
    else
        say "Erstelle Symlink: $CONFIG_DST → $CONFIG_SRC"
        ln -sf "$CONFIG_SRC" "$CONFIG_DST"
    fi
}

# -------------------------------------------------------------------
#  4b. Symlink für TUI-Config erstellen / verwalten
# -------------------------------------------------------------------
setup_tui_symlink() {
    mkdir -p "$GLOBAL_CONFIG_DIR"

    if [ -e "$TUI_DST" ] || [ -L "$TUI_DST" ]; then
        say "TUI-Config existiert bereits: $TUI_DST"

        if confirm "Alte TUI-Config behalten? (Neue wird als .new abgelegt)" "n"; then
            say "Lege neue TUI-Config als ${BOLD}$(basename "$TUI_NEW")${NC} ab."
            cp "$TUI_SRC" "$TUI_NEW"
            info "Vergleiche alte und neue TUI-Config mit:"
            info "  diff $TUI_DST $TUI_NEW"
            info "Bei Gefallen manuell ersetzen:"
            info "  cp $TUI_NEW $TUI_DST"
        elif confirm "Bestehenden Symlink/Datei mit neuer TUI-Config überschreiben?" "y"; then
            say "Überschreibe $TUI_DST"
            ln -sf "$TUI_SRC" "$TUI_DST"
        else
            warn "TUI-Config nicht verlinkt — manuell einrichten mit:"
            info "  ln -sf $TUI_SRC $TUI_DST"
        fi
    else
        say "Erstelle Symlink: $TUI_DST → $TUI_SRC"
        ln -sf "$TUI_SRC" "$TUI_DST"
    fi
}

# -------------------------------------------------------------------
#  5. Abschluss-Info
# -------------------------------------------------------------------
print_instructions() {
    echo ""
    say "Fertig. Environment installiert unter ${BOLD}$ENV_DIR${NC}."
    echo ""
    echo -e "  ${YELLOW}→${NC} Füge diese Zeile in deine Shell-RC ein (z.B. ~/.zshrc, ~/.bashrc):"
    echo ""
    echo -e "    ${BOLD}export OPENCODE_CONFIG_DIR=\"\$HOME/.opencode-env/.opencode\"${NC}"
    echo ""
    echo -e "  ${YELLOW}→${NC} Danach Shell neustarten oder:"
    echo ""
    echo -e "    ${BOLD}source ~/.zshrc   # bzw. ~/.bashrc${NC}"
    echo ""
    echo -e "  ${YELLOW}→${NC} Template für Projekt-Overrides:"
    echo ""
    echo -e "    ${BOLD}$ENV_DIR/opencode-local-override.jsonc${NC}"
    echo ""
}

# -------------------------------------------------------------------
#  Main
# -------------------------------------------------------------------
main() {
    echo ""
    echo -e "${BOLD}OpenCode-Environment Installer${NC}"
    echo ""

    # 0. Dependencies prüfen
    check_dependencies

    # 1. Clone / Update
    clone_or_update_env

    # 2. Dependencies (nur wenn was neu ist)
    if $ENV_UPDATED; then
        echo ""
        install_dependencies
    fi

    # 3. Symlinks
    echo ""
    setup_config_symlink
    echo ""
    setup_tui_symlink

    # 4. Abschluss
    print_instructions

    # Aufräumen
    rm -f /tmp/opencode-env-old-head /tmp/opencode-env-new-head
}

main "$@"
