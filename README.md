# OpenCode-Environment

Globale OpenCode-Umgebung (`opencode.ai`) — lädt Agents, Tools, Skills, MCP-Server und Konfiguration zentral in alle Projekte.

## Installation

```bash
git clone https://github.com/widepatch/OpenCode-Environment.git
cd OpenCode-Environment
./install-environment.sh
```

Das Skript installiert das Environment nach `~/.opencode-env/` und erstellt einen Symlink nach `~/.config/opencode/opencode.jsonc`. Am Ende zeigt es die nötige Umgebungsvariable an, die in die Shell-RC eingetragen werden muss:

```bash
export OPENCODE_CONFIG_DIR="$HOME/.opencode-env/.opencode"
```

Für Updates:
```bash
cd ~/.opencode-env && git pull && git submodule update --init --recursive
```

### Projekt-Overrides

Projekte können mit einer eigenen `opencode.jsonc` und/oder `.opencode/` globale Einstellungen überschreiben. Template: `.opencode-local-override.jsonc` in diesem Repo.

## Projektstruktur

```
.
├── opencode-widepatch-environment.jsonc  # Globale OpenCode-Konfiguration (→ ~/.config/opencode/opencode.jsonc)
├── opencode.example.json                # Vollständiges JSON-Schema als Referenz
├── tui.json                             # Konfiguration des Terminal-UI (TUI)
├── tui.example.json                     # Vollständiges TUI-JSON-Schema als Referenz
├── install-environment.sh               # Installationsskript (→ ~/.opencode-env/)
├── .opencode-local-override.jsonc       # Template für Projekt-spezifische Overrides
│
└── .opencode/                           # Erweiterungen und Kernkonfiguration
    ├── package.json                     # Abhängigkeiten: @opencode-ai/plugin, solid-js
    ├── .gitignore                       # Ignoriert node_modules, lockfiles, .gitignore
    │
    ├── agents/                          # Eigene KI-Agenten
    ├── commands/                        # Eigene Slash-Commands
    ├── mcp/                             # MCP-Server (Git-Submodule)
    ├── plugins/                         # TypeScript-Plugins (Bündel von Tools/Hooks)
    ├── skills/                          # Wiederverwendbare Skill-Anleitungen
    ├── tools/                           # Einzelne TypeScript-Tools
    └── tui/                             # TUI-Erweiterungen (Terminal-UI-Plugins)
```

## Dateibeschreibung

### `opencode-widepatch-environment.jsonc`
Die globale OpenCode-Konfiguration. Wird via Symlink als `~/.config/opencode/opencode.jsonc` geladen und gilt in allen Projekten (kann projekt-lokal überschrieben werden). Definiert u.a.:
- **`model`** – Standard-KI-Modell (z.B. `"anthropic/claude-sonnet-4-5"`)
- **`server.port`** – Port für den OpenCode-Server
- **`autoupdate`** – Automatische Updates (`true` / `false` / `"notify"`)
- Alle weiteren Optionen sind im `opencode.example.json` dokumentiert.

### `opencode.example.json`
Das vollständige JSON-Schema (Draft 2020-12) mit allen konfigurierbaren Eigenschaften: Shell, Loglevel, Server, Commands, Skills, Referenzen, File-Watcher, Snapshots, Plugins, Provider, MCP-Server, LSP, Formatter, Berechtigungen (`permission`), Tool-Output, Kontext-Kompaktierung (`compaction`), Experimentelle Features und mehr. Dient als Referenzdokument.

### `tui.json`
Konfiguration des Terminal User Interface:
- **`theme`** – Farbtheme
- **`keybinds`** – Tastaturbelegungen (z.B. `app_exit`, `diff_toggle`, `help_show`)
- **`scroll_speed`** / **`scroll_acceleration`** – Scrollverhalten
- **`mouse`** – Mausunterstützung
- **`attention`** – Benachrichtigungen bei abgeschlossenen Tasks

### `tui.example.json`
Das vollständige Schema für `tui.json` mit allen konfigurierbaren Tastaturkürzeln und Theme-Optionen.

### `install-environment.sh`
Installiert das Environment nach `~/.opencode-env/`, initialisiert Submodule, installiert npm-Abhängigkeiten und erstellt den globalen Config-Symlink. Zeigt am Ende die nötige Umgebungsvariable an.

### `.opencode-local-override.jsonc`
Template für Projekt-spezifische Overrides. Als `opencode.jsonc` im Projekt-Root ablegen und anpassen — überschreibt/addiert Einstellungen zur globalen Konfiguration (MCPs, Tools, Permissions, Modell, Agents, Instructions).

### `.opencode/`
Enthält alle Erweiterungen des Projekts. Jeder Unterordner hat einen eigenen Zweck:

| Ordner | Zweck | Dateiformat |
|---|---|---|
| `agents/` | Eigene KI-Agenten mit System-Prompt | `.md` mit YAML-Frontmatter |
| `commands/` | Slash-Commands mit `$ARGUMENTS`-Template | `.md` mit YAML-Frontmatter |

| `skills/` | Wiederverwendbare Anleitungen für die KI | `SKILL.md` mit YAML-Frontmatter |
| `tools/` | Einzelne Tools (KI-rufbare Funktionen) | `.ts` (TypeScript) |
| `plugins/` | Gebündelte Tools & Hooks | `.ts` (TypeScript) |
| `tui/` | Terminal-UI-Erweiterungen (SolidJS) | `.ts` (TypeScript) |

### `.opencode/package.json`
Definiert die zwei Kernabhängigkeiten:
- **`@opencode-ai/plugin`** – Das Plugin-SDK (Stellt `tool()`, `Plugin`-Typ und Helfer bereit)
- **`solid-js`** – Reactive UI-Bibliothek für TUI-Plugins

## Tool-System

> Vollständige Dokumentation aller Built-in-Tools: https://opencode.ai/docs/tools

OpenCode lädt Tools aus **vier Quellen** in eine gemeinsame Liste:

| Quelle | Beschreibung |
|---|---|
| **Built-in** | Fest in der CLI-Binärdatei (z.B. `bash`, `read`, `write`, `edit`, `webfetch`) |
| **Custom Tools** | `.ts`-Dateien in `.opencode/tools/` und `~/.config/opencode/tools/` |
| **Plugins** | `tool`-Exporte aus `.opencode/plugins/*.ts` |
| **MCP** | Tools von externen MCP-Servern, mit `<server>_` als Präfix (z.B. `sentry_list-issues`) |

### Filterung und Berechtigungen

- **`permission`-Config** (`opencode.json`) steuert mit Glob-Mustern, welche Tools erlaubt (`allow`), verboten (`deny`) oder rückfragepflichtig (`ask`) sind.
- **`tools`-Config** (deprecated) schaltet Tools global oder pro Agent ein/aus (`true`/`false`).
- **Agent-spezifische Einschränkungen** überschreiben globale Einstellungen – jeder Agent kann eigene `permission`-/`tools`-Regeln haben.
- Letzte passende Regel gewinnt (Last-Match-Wins).

### Priorität bei Namenskollisionen

Custom Tools **überschreiben** Built-in-Tools bei gleichem Namen. Ein eigenes `.opencode/tools/bash.ts` ersetzt also das eingebaute `bash`-Tool.

### Für die KI sind alle Tools gleich

Built-in, Custom, Plugin und MCP – die KI sieht nur `name`, `description` und ein JSON-Parameterschema. Wo der Code ausgeführt wird, ist für den Agenten transparent.

## Konventionen

### Agenten, Commands, Skills
- **Format**: Markdown-Dateien mit **YAML-Frontmatter** (zwischen `---`).
- **Frontmatter-Felder**:
  - Agent: `description`, `mode`, `model`
  - Command: `description` (Body nutzt `$ARGUMENTS` als Platzhalter)
  - Skill: `name`, `description`
- **Body**: Der eigentliche Inhalt (System-Prompt, Anleitung, Command-Text).
- **Benennung**: Dateiname entspricht dem Agent-/Command-/Skill-Namen.

### Tools
- **Format**: TypeScript-Module, die `tool()` aus `@opencode-ai/plugin` verwenden.
- **Struktur**:
  ```ts
  import { tool } from "@opencode-ai/plugin"
  export default tool({
    description: "Beschreibung des Tools",
    args: {
      param: tool.schema.number().describe("Beschreibung"),
    },
    async execute({ param }) {
      return String(param)
    },
  })
  ```
- Args werden mit Zod-ähnlichem Schema (`tool.schema`) definiert.
- `execute()` gibt einen String zurück.

### Plugins
- **Format**: TypeScript-Module mit **benanntem Export** vom Typ `Plugin`.
- Plugins bündeln mehrere Tools unter einem Namen.
- **Struktur**:
  ```ts
  import { type Plugin, tool } from "@opencode-ai/plugin"
  export const MeinPlugin: Plugin = async () => {
    return {
      tool: {
        toolName: tool({ /* ... */ })
      }
    }
  }
  ```

### TUI-Plugins
- **Format**: TypeScript-Module mit Zugriff auf die `TuiPlugin`-API.
- Können Keymaps registrieren, Command-Palette-Einträge hinzufügen und SolidJS-Komponenten rendern (`createComponent`).
- Nutzen den TUI-Kontext für Dialoge, Benachrichtigungen, Datei-Watching und Shell-Integration.

### Allgemein
- **Sprache**: Inhalte sind auf **Deutsch** verfasst.
- **Module**: ES Modules (`import`/`export`).
- **Typisierung**: TypeScript mit strikten Typannotationen.
- **Referenzdateien**: `example.*`-Dateien dienen als Vorlagen/Dokumentation und sind nicht aktiv.

## Technologie-Stack

| Technologie | Rolle |
|---|---|
| TypeScript | Plugin-/Tool-/TUI-Code |
| JSON | Konfiguration & Schemas |
| Markdown + YAML | Agenten, Commands, Skills |
| SolidJS | TUI-Komponenten |
| @opencode-ai/plugin | Plugin-SDK |
| Zod | Schema-Validierung (Tool-Args) |
| Node.js | Runtime |
