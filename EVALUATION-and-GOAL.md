# OpenCode-Environment — Architektur & Goal

## Architektur

```
~/.opencode-env/                                   ← git clone dieses Repos
├── opencode-widepatch-environment.jsonc           ← globale Konfiguration
├── .opencode/                                     ← globale Extensions
│   ├── agents/          (Agent-Definitionen)
│   ├── commands/        (Slash-Commands)
│   ├── tools/           (Custom Tools in TS)
│   ├── skills/          (Skill-Anleitungen)
│   ├── plugins/         (Plugin-Bündel)
│   ├── mcp/             (MCP-Server via Submodule)
│   └── ...
├── install-environment.sh                         ← Installationsskript
└── .opencode-local-override.jsonc                 ← Template für Projekt-Overrides

~/.config/opencode/opencode.jsonc  → symlink → ~/.opencode-env/opencode-widepatch-environment.jsonc
$OPENCODE_CONFIG_DIR              = ~/.opencode-env/.opencode
```

## Ansatz: Global mit `OPENCODE_CONFIG_DIR`

**Warum dieser Ansatz:**
- Einmal installiert, alle Projekte profitieren
- Keine Dateien in Projekt-Repos kopieren nötig
- Globale Config kann projekt-spezifisch überschrieben werden (OpenCode Config Merging)
- `OPENCODE_CONFIG_DIR` verweist direkt auf das `.opencode/`-Verzeichnis des Environment-Repos
- Der Dateiname `opencode-widepatch-environment.jsonc` verhindert Kollisionen mit Projekt-lokalen `opencode.jsonc`

**Config Merging (OpenCode-native, später überschreibt früher):**

| Prio | Quelle |
|---|---|
| 1 | Remote Config (`.well-known/opencode`) |
| 2 | `~/.config/opencode/opencode.jsonc` ← **global (unser Environment)** |
| 3 | `OPENCODE_CONFIG` env var |
| 4 | `./opencode.jsonc` ← **projekt-spezifische Overrides** |
| 5 | `./.opencode/` ← **projekt-spezifische Erweiterungen** |
| 6 | `OPENCODE_CONFIG_CONTENT` env var |
| 7 | Managed Config |

→ Projekt-Einstellungen überschreiben/ergänzen die globalen aus dem Environment.

**`OPENCODE_CONFIG_DIR`:**
Dieser Env-Var sagt OpenCode, wo es nach `agents/`, `commands/`, `tools/`, `skills/`, `plugins/` suchen soll.
Wenn gesetzt, wird dieses Verzeichnis **statt** des lokalen `.opencode/` gelesen (und merged mit einem allfälligen lokalen `.opencode/`).

## Installation (Einmalig)

```bash
git clone https://github.com/widepatch/OpenCode-Environment.git
cd OpenCode-Environment
./install-environment.sh
```

Das Skript:
1. Cloned/synct das Repo nach `~/.opencode-env/`
2. Initialisiert Git-Submodule (MCPs)
3. Führt `npm install` in den MCP-Servern aus
4. Erstellt Symlink `~/.config/opencode/opencode.jsonc` → `~/.opencode-env/opencode-widepatch-environment.jsonc`
5. Zeigt die nötige `OPENCODE_CONFIG_DIR`-Zeile für die Shell-RC an

**Der User muss dann einmalig in seine Shell-RC eintragen:**
```bash
export OPENCODE_CONFIG_DIR="$HOME/.opencode-env/.opencode"
```

## Projekt-Overrides

Jedes Projekt kann eine eigene `opencode.jsonc` und/oder `.opencode/` haben.
Das Template `.opencode-local-override.jsonc` im Environment-Repo zeigt alle Möglichkeiten.

Typische Overrides:
- **MCPs de-/aktivieren**: `"mcp": { "sentry": { "enabled": false } }`
- **Tools filtern**: `"tools": { "sentry_*": false }`
- **Modell anpassen**: `"model": "anthropic/claude-sonnet-4-5"`
- **Permissions**: `"permission": { "bash": "ask" }`

## Update

```bash
cd ~/.opencode-env && git pull && git submodule update --init --recursive
```

Alternativ das `install-environment.sh`-Skript erneut ausführen (es erkennt das existierende Verzeichnis und updated nur).

## Design-Entscheidungen

| Frage | Entscheidung |
|---|---|
| Global vs. Per-Project | Global via `OPENCODE_CONFIG_DIR`, Projekt über lokale `opencode.jsonc`/`.opencode/` overriden |
| Config-Dateiname | `opencode-widepatch-environment.jsonc` — vermeidet Konflikte mit Projekt-eigenen `opencode.jsonc` |
| Symlink oder Kopieren | Symlink `~/.config/opencode/opencode.jsonc` → `~/.opencode-env/opencode-widepatch-environment.jsonc` |
| Submodul oder Clone | Normales Git-Clone des Environment-Repos; MCPs als Submodul innerhalb des Repos |
| `OPENCODE_CONFIG_DIR` | Zeigt auf `.opencode/` des Environment-Repos; User setzt die Variable selbst |
