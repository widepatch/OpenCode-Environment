# ANLEITUNG — OpenCode-Environment

Detaillierte Erklärung aller neu angelegten Dateien und wie sie zusammenspielen.

---

## Übersicht der neuen Dateien

| Datei | Zweck |
|---|---|
| `opencode-widepatch-environment.jsonc` | Globale OpenCode-Konfiguration (umbenannt von `opencode.jsonc`) |
| `install-environment.sh` | Installationsskript — richtet das Environment systemweit ein |
| `.opencode-local-override.jsonc` | Template für Projekt-spezifische Overrides der globalen Config |
| `EVALUATION-and-GOAL.md` | Architektur-Dokumentation & Design-Entscheidungen |
| `README.md` | Aktualisiert mit Installations-Anleitung und neuer Struktur |

---

## `opencode-widepatch-environment.jsonc`

**Warum umbenannt?**

Die Datei hiess vorher `opencode.jsonc`. OpenCode sucht beim Start im aktuellen Verzeichnis nach `opencode.json`/`opencode.jsonc` und traversiert hoch bis zum nächsten Git-Root. Wäre dieses Repo selbst das Arbeitsverzeichnis, würde OpenCode die Datei als **Projekt-Config** laden — und dann **mit der globalen Config mergen**, die identisch ist. Das führt zu doppelten/unerwarteten Einträgen.

Durch die Umbenennung auf einen **nicht-standardisierten Namen** wird dieser Autodetection-Mechanismus umgangen. Die Datei wird ausschliesslich über den Symlink `~/.config/opencode/opencode.jsonc` → `~/.opencode-env/opencode-widepatch-environment.jsonc` geladen — also nur an der globalen Config-Position, wo sie hingehört.

**Inhalt:**
- `"model"`: Standard-KI-Modell (z.B. `"anthropic/claude-sonnet-4-5"`)
- `"server"`: Port und Hostname für `opencode serve` / `opencode web`
- `"lsp"`: Language-Server-Protokoll (eingebaute LSP-Server aktiviert)
- `"autoupdate"`: Auto-Update deaktiviert
- Alle weiteren Optionen sind auskommentiert dokumentiert (Provider, Agents, Commands, MCPs, Permissions, Formatter, Plugins etc.)

**Ladeort:** `~/.config/opencode/opencode.jsonc` (via Symlink, erstellt von `install-environment.sh`)

**Precedence:** Wird als globale Config geladen, kann von Projekt-`opencode.jsonc` überschrieben werden.

---

## `install-environment.sh`

**Zweck:** Installiert dieses Repo als zentrale, systemweite OpenCode-Umgebung.

**Was es tut (Schritt für Schritt):**

### Phase 0: Abhängigkeiten prüfen

1. **Sind `git` und `npm` installiert?**
   - Prüft mit `command -v`, ob beide im `$PATH` verfügbar sind
   - Falls nicht: Fehlermeldung mit Install-Link, Exit-Code 1

### Phase 1: Environment-Repo clonen / updaten

2. **Existiert `~/.opencode-env/` bereits?**
   - **Ja:** Interaktive Rückfrage: *„Update ausführen?“* [J/n]
     - **Ja:** `git pull --ff-only` auf den neuesten Stand
     - **Nein:** Update wird übersprungen, Script geht direkt zur Symlink-Phase
   - **Nein:** Clont das Repo von GitHub nach `~/.opencode-env/`

### Phase 2: Submodule + npm (nur nach erfolgreichem Update/Clone)

2. **Initialisiert Git-Submodule**
   - `git submodule update --init --recursive`
   - Betrifft `.opencode/mcp/` — das MCP-Server-Repository

3. **Installiert npm-Abhängigkeiten**
   - Für jeden MCP-Server mit `package.json`
   - Für `.opencode/package.json` (Plugin-SDK `@opencode-ai/plugin`, SolidJS)

### Phase 3: Config-Symlink (immer ausgeführt)

4. **Prüft, ob `~/.config/opencode/opencode.jsonc` bereits existiert**
   - **Nein:** Erstellt Symlink direkt → fertig
   - **Ja:** Interaktive Rückfrage: *„Alte Config behalten?“* [j/N]
     - **Ja (alte Config behalten):** Die neue Config wird als `opencode-widepatch-environment.jsonc.new` neben der alten abgelegt — inklusive Changelog-Kommentar mit Git-Log der Config-Änderungen. Der existierende Symlink bleibt unangetastet. Der User kann dann manuell mit `diff` vergleichen und mergen.
     - **Nein (überschreiben):** Zweite Rückfrage: *„Bestehenden Symlink/Datei mit neuer Config überschreiben?“* [J/n]
       - **Ja (Recommended):** `ln -sf` überschreibt den Symlink
        - **Nein:** Script erklärt, warum der Symlink nötig ist und wie er manuell angelegt werden kann — bricht dann mit Exit-Code 1 ab

### Phase 4: Abschluss

5. **Zeigt Anweisungen für den User**
   - Die `export OPENCODE_CONFIG_DIR=…`-Zeile für die Shell-RC
   - Pfad zum Override-Template

**Was es NICHT tut (bewusst):**
- Es trägt **nicht** automatisch die Umgebungsvariable in Shell-Konfigurationsdateien ein (weil jeder User eine andere Shell/Setup hat)
- Es führt **kein** `npm run build` aus (nur `npm install`)
- Es ändert **keine** Projekt-Dateien ausserhalb von `~/.opencode-env/`

**Ausführung:**

```bash
git clone https://github.com/widepatch/OpenCode-Environment.git
cd OpenCode-Environment
./install-environment.sh
```

---

## `.opencode-local-override.jsonc`

**Zweck:** Dokumentiert und demonstriert, wie ein Entwickler in **seinem eigenen Projekt** die globale OpenCode-Config überschreiben oder ergänzen kann — ohne das Environment-Repo ändern zu müssen.

**Verwendung:**
1. Aus dem Environment-Repo kopieren:
   ```bash
   cp ~/.opencode-env/.opencode-local-override.jsonc ./mein-projekt/opencode.jsonc
   ```
2. Im Ziel-Projekt anpassen: Kommentare entfernen, Werte setzen

**Funktionsweise:** OpenCode **merged** Config-Quellen. Die projekt-lokale `opencode.jsonc` (Prioriät 4) überschreibt gleichnamige Keys der globalen Config (Priorität 2). Nicht erwähnte Keys bleiben von der globalen Config erhalten.

**Dokumentierte Override-Möglichkeiten:**

| Sektion | Beschreibung |
|---|---|
| `"mcp"` | MCP-Server de-/aktivieren (`"enabled": false`) oder neue hinzufügen (lokal/remote) |
| `"tools"` | Tools per Glob deaktivieren (z.B. `"sentry_*": false`) |
| `"model"` | Überschreibt das Standard-Modell |
| `"small_model"` | Überschreibt das Lightweight-Modell |
| `"permission"` | Berechtigungen pro Projekt (edit, bash, webfetch etc.) |
| `"instructions"` | Zusätzliche Instruction-Dateien (z.B. `AGENTS.md`) |
| `"agent"` | Projekt-spezifische Agents definieren |
| `.opencode/` | Zusätzlich kann ein Projekt-lokales `.opencode/`-Verzeichnis agents/commands/skills/tools/plugins enthalten |

**Wichtig:** Keys, die du im Override **nicht** setzt, bleiben aus der globalen Config erhalten. Du musst also nicht die gesamte Config duplizieren — nur das, was du ändern willst.

---

## `EVALUATION-and-GOAL.md`

**Zweck:** Dokumentiert die Architektur, das Config-Merging-Modell und alle Design-Entscheidungen.

**Inhalt:**
- ASCII-Diagramm der Verzeichnisstruktur (`~/.opencode-env/` und `~/.config/opencode/`)
- Erklärung des gewählten Ansatzes (Global mit `OPENCODE_CONFIG_DIR`)
- Tabelle der Config-Merging-Precedence (welche Quelle wann greift)
- Installations- und Update-Anweisungen
- Tabelle aller Design-Entscheidungen mit Begründung

---

## Wie alles zusammenspielt

```
                          ┌─────────────────────────────┐
                          │  install-environment.sh      │
                          │  cloned nach                 │
                          │  ~/.opencode-env/            │
                          └─────────────┬───────────────┘
                                        │
                    ┌───────────────────┼───────────────────┐
                    ▼                   ▼                   ▼
    ┌──────────────────────┐ ┌──────────────────┐ ┌──────────────────────┐
    │ opencode-widepatch-  │ │ .opencode/       │ │ .opencode-local-     │
    │ environment.jsonc    │ │ agents/          │ │ override.jsonc       │
    │                      │ │ commands/        │ │                      │
    │ (globale Config)     │ │ tools/           │ │ (Template für User)  │
    │         │            │ │ skills/          │ │         │            │
    │         ▼            │ │ plugins/         │ │         ▼            │
    │  ~/.config/opencode/ │ │ mcp/             │ │  ./projekt/           │
    │  opencode.jsonc      │ │         │        │ │  opencode.jsonc       │
    │  (Symlink)           │ │         ▼        │ │  (Projekt-Override)   │
    └──────────────────────┘ │ $OPENCODE_       │ └──────────────────────┘
                             │ CONFIG_DIR       │
                             │ zeigt hierher    │
                             └──────────────────┘

OpenCode lädt:
  1. ~/.config/opencode/opencode.jsonc     (globale Config, merge)
  2. $OPENCODE_CONFIG_DIR/                 (.opencode Extensions, merge)
  3. ./opencode.jsonc                      (Projekt-Override, merge)
  4. ./.opencode/                          (Projekt-Extensions, merge)
```

---

## Beteiligte Umgebungsvariablen

| Variable | Wert | Gesetzt von |
|---|---|---|
| `OPENCODE_CONFIG_DIR` | `$HOME/.opencode-env/.opencode` | **User manuell** in Shell-RC |
| `OPENCODE_ENV_DIR` (optional) | Alternatives Installationsverzeichnis | User (überschreibt Default `~/.opencode-env`) |

`OPENCODE_CONFIG_DIR` sorgt dafür, dass OpenCode die Extensions (Agents, Commands, Skills, Tools, Plugins) aus dem Environment-Repo lädt, statt nur aus dem lokalen `.opencode/` des Projekts.

---

## Update-Workflow

```bash
cd ~/.opencode-env
git pull
git submodule update --init --recursive
# ggf. npm install in MCPs wiederholen:
for d in .opencode/mcp/mcp/*/; do [ -f "$d/package.json" ] && (cd "$d" && npm install --production); done
[ -f .opencode/package.json ] && (cd .opencode && npm install)
```

Oder einfach `install-environment.sh` erneut ausführen — es erkennt das existierende Verzeichnis und updated nur.
