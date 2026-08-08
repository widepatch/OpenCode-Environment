# OpenCode-Environment

Projekt zum erlernen und aufsetzen einer OpenCode-Umgebung (`opencode.ai`) — lädt Agents, Tools, Skills, MCP-Server und Konfiguration.

Dieses Repository funktioniert theoretisch Plattformübergreifend, ist aber für Linux gemacht. 
Es erklärt jedoch auch für Mac und Windows User pefekt wie man OpenCode richtig nutzt und einstellt. 
Darunter zählt besonders die Projektspezifische lokale .opencode/ Verzeichnisstruktur. 

Die .sh Skripte sind zwar für Linux Umgebungen, können aber auf jedem Betriebsystem vom User manuell reproduziert werden.
Sie dienen ausschließlich der Automation für die Installtion der Umgebung auf dem eigenen System.

Die Skripte selbst dienen auch der Dokumentation.
Ich empfehle dieser README.md Schritt für Schritt zu folgen.
Sie verlinkt auf alle relevanten Files.
Jedes File, ob `.jsonc` oder `.md` ist mit Docstrings versehen und dient der Dokumentation.

Dieses Dokument ist neben der offiziellen Doku (hier link einfügen) als eine gute Einweisung in OpenCode Allgemein zu verstehen. Es ist wie ein Benutzerhandbuch für OpenCode. 

Das Repository ist zu verstehen als Basis-Scaffolding für eine OpenCode Agentenumgebung, welches belibig erweiterbar ist, darum empfehle ich von Anfang an einen Fork auf dieses Repo zu verwenden

```bash
# gh cli command um einen fork zu erstellen
```

Es dauert ungefähr 30-60min Lesezeit um alle Files zu lesen und nachzuvollziehen.
Ich gebe mir mühe es so einfach wie möglich zu erklären.


### Projekt-Overrides

Die unter dem Dach der Linux Foundation angesiedelte Agentic AI Foundation (AAIF) bündelt als vendor-neutrale Organisation offene Standards für autonome KI-Agenten, darunter den branchenübergreifenden Standard AGENTS.md. Dieser definiert plattformunabhängige Projektinstruktionen. 

Während der Standard selbst offen ist, nutzen Werkzeuge wie OpenCode spezifische Scaffolding-Strukturen (wie das Verzeichnis .opencode/).

```bash
# Basis-Struktur nach AI-Coding-Konvention:
# AGENTS.md = Projektinstruktionen für KI-Agenten (wird von immer mehr Tools als Standard erkannt:
#   Claude Code, Cursor, OpenCode, etc.)
# opencode.jsonc = Projekt-spezifische OpenCode-Konfiguration (JSONC mit Kommentaren)
# .opencode/agents/ = Eigene Agenten mit System-Prompts (.md + YAML-Frontmatter)
# .opencode/commands/ = Slash-Commands ($ARGUMENTS-Template, .md + YAML-Frontmatter)
# .opencode/skills/ = Wiederverwendbare Skills (SKILL.md + YAML-Frontmatter)

mkdir -p .opencode/agents .opencode/commands .opencode/skills
touch AGENTS.md opencode.jsonc
```

OpenCode hat darüberhinaus eine eigene Konfig Hierachie... Bevor du hier weiterließt Lese unbedingt die Doku auf https://opencode.ai/docs/config/ Ich empfehle dringend jedem diese durchzulesen (Lesezeit: 10min) Dort steht exakt alles was man wissen muss um dieses Repository zu verstehen.

Wenn man OpenCode im Terminal startet, traversiert es aus dem aktuellen Project Root `./` immer weiter.... BlABLABLA (hier die opencode.ai Quelle einfügen)

Hier ist der Knackpunkt den Du verstehen musst:
Die Lokalen `./` Konfigurationsdateien `opencode.jsonc` und/oder `.opencode/`, werden dabei mit der Globalen Konfiguration gemerged. Das heißt die Globalen Konfigurationsdateien liegen in ~/.config/opencode und lokale config ergänzen diese Globale Konfig zusätzlich, oder überschreiben diese!

Also: `opencode.jsonc` und/oder `.opencode/` mergen oder überschreiben die globalen Einstellungen im Projekt.


## Projektstruktur erklärt

Die Datei `opencode.jsonc` enthält die OpenCode-Konfiguration.

Das Skript `install-environment.sh` kopiert die Umbegung nach (erkläre hier wie das Skript funktioniert)
Ein Symlink wird erstellt auf...
Dadurch spiegelt die opencode.jsonc die Globale Konfiguration.

Projekt-lokale Overrides erfolgen über eine eigene `opencode.jsonc` im jeweiligen Projekt-Root, die mit der globalen Konfiguration gemerged wird. 

Die Datei `opencode-local-override.jsonc` dient hier nur als Referenz. Diese kopierst du letztendlich in dein eigenes Projekt rein und benennst die Datei um:

```bash
cp opencode-local-override.jsonc ~/your/example/project-path/opencode.json 
```

Die `tui.json` registriert ein oder mehrere Plugins, die die Terminal-Benutzeroberfläche erweitern. Sie wird von OpenCode automatisch aus dem aktuellen Arbeitsverzeichnis geladen. Egal ob Global oder Lokal.

Das Wort Global und Lokal werden wir öfters hören.

(Hier die Wortdefinitionen von Global und Lokal definieren, es geht um ~/.config/opencode (global) und ~/your-project (lokal)

Referenzdateien liegen unter `reference/` und erhalten die offiziellen jsonc Struktur Files (1000 Zeilen+) Die sind nicht perfekt aktuell

Die Originalquelle der Files ist: hier einfügen:

reference_opencode.jsonc # Offizielle volls
reference_tui.jsonc


Du als User brauchst Sie quasi NIE, aber dort ist die vollständige Json Struktur definiert. Das kann hilfreich sein wenn man Fehler debuggen will in der eigenen jsonc struktur etc... 
Da sie sehr Context Heavy sind (1000-3000 Zeilen), werden diese auch bewusst in der opencode.jsonc Ignoriert, kann für Debugging aber hilfreich sein. bla bla bla

TODO: (noch nicht gemacht, aber dass muss in opencode.jsonc)
```json
{
  "$schema": "https://opencode.ai/config.json",
  "watcher": {
    "ignore": [
      "geheime-datei.txt", <--- in dem fall ./references/**
      "config/secrets/**"
    ]
  }
}

```

!!!
Also zur Erinnerung GLOBAL Config vs Local Config: 

OpenCode lädt zum Programmstart:
.opencode/ und die darinliegenden Subdirectories (Agents, Commands, Skills,) 
opencode.json(c)

```text
OPENCODE.AI DOKUMENTATION (offizielle Konvention):

Config:
  - Per-project: opencode.json(c) im Projekt-Root
  - .opencode/ wird nach dem Config-Merge geladen
  - Plural-Subdirs: agents/, commands/, modes/, plugins/, skills/, tools/, themes/

Agents (.md + YAML-Frontmatter in .opencode/agents/):
  - Frontmatter: description (required), mode (primary/subagent/all), model,
    temperature, permission, prompt, steps, disable, hidden, color, top_p
  - Dateiname = Agent-Name

Commands (.md + YAML-Frontmatter in .opencode/commands/):
  - Frontmatter: description, agent, model, subtask
  - Body: $ARGUMENTS, $1, $2, ..., !`cmd`, @path/to/file
  - Dateiname = Command-Name

Skills (SKILL.md + YAML-Frontmatter in .opencode/skills/<name>/):
  - Frontmatter: name (required, muss Directory-Namen matchen),
    description (required, 1-1024 Zeichen), license, compatibility, metadata
  - Name: lowercase alphanumeric, single hyphens, 1-64 Zeichen
  - RegEx: ^[a-z0-9]+(-[a-z0-9]+)*$

Instructions:
  - "instructions": ["AGENTS.md", "docs/style.md"] in opencode.json
  - AGENTS.md = Standard-Instruktionsdatei (wird von immer mehr AI-Tools erkannt)
```

Bei der obenliegenden Struktur handelt es sich jedigklich um das Lokale Projektspezifische Scaffolding NICHT um die Globale Config.

Die Globale Config umfasst alle Dateien die in diesem Repo unter `./opencode` liegen. 

Die `tui.json` ist primär als **globale Konfiguration** im Verzeichnis `~/.config/opencode/tui.json` vorgesehen.

Du kannst TUI-Einstellungen (wie Themes oder Keybinds) aber alternativ auch direkt in der **lokalen `opencode.jsonc**` (im Projektstamm) über einen `"tui"`-Block hinterlegen.

* **Globale `tui.json**`: Gilt systemweit für alle Projekte.
* **Projekt-Ebene (`opencode.jsonc`)**: Lokale Einstellungen überschreiben die globalen Werte.


Das heißt im Fazit und Klartext: Der Obenliegende Ausschnitt der OPENCODE.AI DOKUMENTATION repräsentiert NUR die Lokale Config, während ./opencode in diesem Repository die vollständige Globale Konfig unter ~/.config/opencode Repräsentiert.

Also: Die Lokale Projektspezifische Config ist minimal:
AGENTS.md
opencode.jsonc
.opencode/
  /agents/
  /commands/
  /skills/

Das ist sehr wichtig das dem User richtig zu erklären
!!!


!!! In dem Abschnitt die Skripte erklären in ./install-scripts/
1. **Argument prüfen** — Nimmt `<pfad/zum/repo>` als Argument. Existiert das Verzeichnis nicht, wird es angelegt.
2. **`.opencode/`-Struktur** — Erstellt `agents/`, `commands/`, `skills/` mit `.gitkeep`, damit Git leere Ordner trackt.
3. **`opencode.jsonc`** — Nur wenn noch keine vorhanden: Schreibt eine minimale Projekt-Config mit `$schema`-URL und auskommentierten Beispielen (`model`, `instructions`).
4. **`AGENTS.md`** — Nur wenn noch keine vorhanden: Schreibt ein Template mit Platzhaltern für Sprache, Konventionen, Testing und Regeln.
5. **Abschluss-Info** — Zeigt den erzeugten Filetree und Hinweise zur Anpassung und optionalen `.gitignore`.

## Kopieren des gesamten `.opencode/`-Ordners

Da `.opencode/` bereits im Repository existiert, kannst du den gesamten Ordner
statt des Scaffold-Skripts auch direkt in dein Zielprojekt kopieren:

```bash
cp -r .opencode/ <pfad/zum/repo>/
```

Das ist nützlich, wenn du deine eigene Umgebung projektspezifisch mit eigenen
Plugins und Tools ausstatten willst. In der Praxis kopiert man den Ordner ins
Ziel, wirft erstmal alles raus was man nicht braucht und fängt dort an eigene
Agenten, Skills und Tools zu entwickeln.

**Wichtiger Sidefact:** Aus Sicht des LLM sind Tools und MCP-Server identisch —
beide erscheinen als `name`, `description` und JSON-Parameterschema. Der
Unterschied liegt ausschließlich in der Schnittstelle:

| | Tool (.ts) | MCP-Server |
|---|---|---|
| Ausführung | Lokal als JS-Code | Externer Serverprozess |
| Gut für | CI/Testing (schnell, kein Netzwerk) | CD/Infrastruktur (zentrale Dienste) |
| Deployment | In `.opencode/tools/` ablegen | Via `mcp`-Config einbinden |
!!!

!!! Der Abschnitt muss weiter hoch unter ## Projektstruktur erklärt 
## Dateibeschreibung

### `opencode.jsonc`
Die globale OpenCode-Konfiguration. Wird via Symlink als `~/.config/opencode/opencode.jsonc` geladen und gilt in allen Projekten (kann projekt-lokal überschrieben werden). Definiert u.a.:
- **`model`** – Standard-KI-Modell (z.B. `"anthropic/claude-sonnet-4-5"`)
- **`server.port`** – Port für den OpenCode-Server
- **`autoupdate`** – Automatische Updates (`true` / `false` / `"notify"`)
- Alle weiteren Optionen sind in `reference/reference_opencode.jsonc` dokumentiert.

### `reference/reference_opencode.jsonc`
Das vollständige JSON-Schema (Draft 2020-12) mit allen konfigurierbaren Eigenschaften: Shell, Loglevel, Server, Commands, Skills, Referenzen, File-Watcher, Snapshots, Plugins, Provider, MCP-Server, LSP, Formatter, Berechtigungen (`permission`), Tool-Output, Kontext-Kompaktierung (`compaction`), Experimentelle Features und mehr. Dient als Referenzdokument.

### `tui.json`
Konfiguration des Terminal User Interface. Gehört ins **Projekt-Root** (neben `opencode.jsonc`) und registriert ein oder mehrere Plugins, die die Terminal-Benutzeroberfläche erweitern:
- **`theme`** – Farbtheme
- **`keybinds`** – Tastaturbelegungen (z.B. `app_exit`, `diff_toggle`, `help_show`)
- **`scroll_speed`** / **`scroll_acceleration`** – Scrollverhalten
- **`mouse`** – Mausunterstützung
- **`attention`** – Benachrichtigungen bei abgeschlossenen Tasks

### `reference/reference_tui.jsonc`
Das vollständige Schema für `tui.json` mit allen konfigurierbaren Tastaturkürzeln und Theme-Optionen. Dient als Referenzdokument.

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
!!!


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
