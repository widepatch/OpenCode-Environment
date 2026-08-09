# OpenCode-Environment

- [Kurzbeschreibung](#kurzbeschreibung)
- [Quickstart](#quickstart)
- [Bevor du weiterliest](#bevor-du-weiterliest)
- [Global vs. Lokal — das musst du verstehen](#global-vs-lokal--das-musst-du-verstehen)
- [Installation](#installation)
- [Projektstruktur](#projektstruktur)
- [Neues Projekt aufsetzen](#neues-projekt-aufsetzen)
- [OpenCode-Konventionen](#opencode-konventionen)
- [Tool-System](#tool-system)
- [Referenzdateien](#referenzdateien)
- [Technologie-Stack](#technologie-stack)

---

## Kurzbeschreibung

Projekt zum Erlernen und Aufsetzen einer OpenCode-Umgebung (`opencode.ai`) — lädt Agents, Tools, Skills, MCP-Server und Konfiguration.

Dieses Repository funktioniert theoretisch plattformübergreifend, ist aber für Linux gemacht. Es erklärt jedoch auch für Mac- und Windows-User perfekt, wie man OpenCode richtig nutzt und einstellt. Darunter zählt besonders die projektspezifische lokale `.opencode/`-Verzeichnisstruktur.

Die `.sh`-Skripte sind zwar für Linux-Umgebungen, können aber auf jedem Betriebssystem vom User manuell reproduziert werden. Sie dienen ausschließlich der Automation für die Installation der Umgebung auf dem eigenen System.

Die Skripte selbst dienen auch der Dokumentation. Ich empfehle, dieser README.md Schritt für Schritt zu folgen. Sie verlinkt auf alle relevanten Files. Jedes File, ob `.jsonc`, `.sh` oder `.md`, ist mit Docstrings versehen und dient der Dokumentation.

Es dauert ungefähr 30–60 Minuten Lesezeit, um alle Files zu lesen und nachzuvollziehen. Ich gebe mir Mühe, es so einfach wie möglich zu erklären.

---

## Quickstart

Siehe **[QUICKSTART.md](QUICKSTART.md)** für die minimale Installationsanleitung.

Kurzfassung:

```bash
git clone https://github.com/widepatch/OpenCode-Environment.git
cd OpenCode-Environment
./install-scripts/install-environment.sh
```

Das Skript installiert das Environment nach `~/.opencode-env/` und erstellt einen Symlink. Am Ende zeigt es die nötige Umgebungsvariable an:

```bash
export OPENCODE_CONFIG_DIR="$HOME/.opencode-env/.opencode"
```

---

## Bevor du weiterliest

Das Repository ist als Basis-Scaffolding für eine OpenCode-Agentenumgebung zu verstehen, welches beliebig erweiterbar ist. Darum empfehle ich von Anfang an, einen Fork auf dieses Repo zu verwenden, da dies zu Deiner eigenen Dokumentation dient:

```bash
gh repo fork widepatch/OpenCode-Environment --clone
```

Ich empfehle dringend jedem, die offizielle Doku auf https://opencode.ai/docs/config/ durchzulesen (Lesezeit: 10 Minuten). Dort steht exakt alles, was man wissen muss, um dieses Repository zu verstehen.

Darüber hinaus lohnt es sich, die Grundlagen von Agentic Engineering zu verstehen. Auch wenn es hier in erster Linie um Agenten geht und nicht um Vektordatenbanken — wer weiss, was ein LLM, eine Vektordatenbank und ein Embedding Model ist, der versteht, wohin die Reise gehen kann. Es geht letztendlich darum, vom Vibe Coding wegzukommen und im Kern zu verstehen, wie LLMs arbeiten.

Inspiriert haben mich besonders die IBM-Videos über Agentic Engineering — sie zeigen exzellent, wie man Agenten mit den richtigen Tools ausstattet. Ebenso hoch interessant ist das Google-Whitepaper *"The New SDLC With Vibe Coding"* (Addy Osmani et al.), das Agentic Engineering als disziplinierten Entwicklungsansatz beschreibt: weg vom schnellen "Vibe Coding"-Prototyping, hin zu systematischen Workflows, bei denen LLMs als semi-autonome Agenten unter strengen Vorgaben, automatisierten Tests und menschlicher Führung arbeiten.

Letztlich geht es darum, jeden Token effizient zu nutzen. OpenCode ist mein Favorit unter den Open-Source-Code-Agents, weil er so modular ist — Plugins, Erweiterungen, man kann damit wirklich alles tun, was man will.

---

## Global vs. Lokal — das musst du verstehen

Hier ist der Knackpunkt: OpenCode unterscheidet zwischen **globaler** und **lokaler** Konfiguration.

**Global** = `~/.config/opencode/`  
Das ist deine systemweite OpenCode-Konfiguration. Sie gilt für alle Projekte auf deinem Rechner.

**Lokal** = `./opencode.jsonc` + `./.opencode/` im Projekt-Root  
Das ist deine projektspezifische Konfiguration. Sie liegt im Root deines jeweiligen Projekts.

Wenn du OpenCode im Terminal startest, traversiert es aus dem aktuellen Projekt-Root `./` immer weiter das Dateisystem hoch und lädt dabei alle Konfigurationsdateien ein.

Die lokalen `./`-Konfigurationsdateien `opencode.jsonc` und/oder `.opencode/` werden dabei mit der globalen Konfiguration **gemerged**. Das heißt, die globalen Einstellungen in `~/.config/opencode/` werden durch lokale Config **ergänzt** oder **überschrieben**.

Die Merge-Precedence (spätere Quelle überschreibt frühere):

```
1. Remote      (.well-known/opencode)
2. Global      (~/.config/opencode/opencode.jsonc) ← dieses Environment
3. Projekt     (./opencode.jsonc)                   ← deine Projekt-Overrides
4. .opencode   (./.opencode/)                       ← lokale Erweiterungen
```

OpenCode lädt zum Programmstart standardmäßig:

```
.opencode/         und die darinliegenden Subdirectories (agents, commands, skills, …)
opencode.json(c)   im jeweiligen Verzeichnis
```

Im Klartext: Dieses Repository repräsentiert die **globale** Konfiguration unter `~/.config/opencode/`. Deine eigenen Projekte nutzen nur die minimale lokale Struktur:

```
AGENTS.md
opencode.jsonc
.opencode/
  agents/
  commands/
  skills/
```

Das ist auch gleich meine persönliche Best Practice: **Alles, was projektübergreifend gilt, gehört nach Global. Alles, was projektspezifisch ist, nach Lokal.** Eine saubere Trennung spart dir Redundanz und hält deine Projekte schlank. Die globale Umgebung installierst du einmal, die lokalen Overrides pflegst du pro Projekt — fertig.

**Merke:** Alles, was dieses Repository als globale Konfiguration abbildet — Agents, Commands, Skills, Tools, Plugins, TUI-Plugins, Themes — funktioniert genauso auch **lokal**. Du könntest `.opencode/` und die `.jsonc`-Dateien eins zu eins in ein beliebiges Projekt kopieren, und OpenCode würde sie laden. Global und Lokal unterscheiden sich nur im Ablageort (`~/.config/opencode/` vs. `./`), nicht in dem, was möglich ist. Wie das genau funktioniert, ist in der Template-Datei `opencode-local-override.jsonc` dokumentiert. Sie ist lediglich eine Beispiel-`opencode.jsonc` — dort siehst du, wie du globale Einstellungen pro Projekt nicht nur überschreiben, sondern auch explizit **deaktivieren** kannst (z.B. einen globalen MCP-Server mit `"enabled": false` ausschalten).

An dieser Stelle ist es wichtig zu verstehen, was ein Agent, ein Command und ein Skill ist. Falls du diese Grundlagen noch nicht beherrschst, empfehle ich, das erstmal nachzuholen, bevor du hier weitermachst.

- **Agent** = eine Persönlichkeit (System-Prompt)
- **Command** = ein Slash-Befehl (z.B. `/deploy`)
- **Skill** = eine wiederverwendbare Anleitung (`.md`-File)
- **Tool vs. MCP** = im Kern das Gleiche, nur andere Schnittstelle — ein MCP liefert Daten von externen Servern


---

## Installation

### `install-scripts/install-environment.sh`

Installiert dieses Repo als zentrale, systemweite OpenCode-Umgebung nach `~/.opencode-env/`.

Das Skript arbeitet in fünf Schritten:

1. **Clone / Update** — Clont das Repo nach `~/.opencode-env/`. Existiert es bereits, wird interaktiv ein `git pull` angeboten.
2. **Submodule + npm install** — Initialisiert Git-Submodule und installiert npm-Abhängigkeiten für MCP-Server und das Plugin-SDK.
3. **Symlink opencode.jsonc** — Erstellt `~/.config/opencode/opencode.jsonc` → `~/.opencode-env/opencode.jsonc`. Existiert bereits eine Config, wird interaktiv gefragt: Alte Config behalten? Dann wird die neue als `.new` abgelegt (mit Changelog), und du kannst selbst mit `diff` vergleichen.
4. **Symlink tui.json** — Verlinkt `~/.config/opencode/tui.json` → `~/.opencode-env/tui.json` (interaktiv, bricht aber nicht ab).
5. **Abschluss-Info** — Zeigt die `OPENCODE_CONFIG_DIR`-Zeile für deine Shell-RC und den Pfad zum Override-Template.

```bash
./install-scripts/install-environment.sh
```

Updates führst du durch, indem du das Skript einfach erneut ausführst — es erkennt das existierende Verzeichnis und updated nur.

### Kopieren des `.opencode/`-Ordners

Normalerweise wird dieses Repo via `install-environment.sh` nach `~/.opencode-env/` geclont und per Symlink global eingebunden. Möchtest du stattdessen das `.opencode/`-Verzeichnis direkt in ein eigenes Projekt übernehmen, kannst du es auch manuell kopieren:

```bash
cp -r .opencode/ <pfad/zum/repo>/
```

Das ist nützlich, wenn du deine eigene Umgebung projektspezifisch mit eigenen Plugins und Tools ausstatten willst. In der Praxis kopiert man den Ordner ins Ziel, wirft erstmal alles raus, was man nicht braucht, und fängt dort an, eigene Agenten, Skills und Tools zu entwickeln.

---

## Projektstruktur

| Datei / Ordner | Beschreibung |
|---|---|
| `opencode.jsonc` | Globale OpenCode-Konfiguration. Wird via Symlink als `~/.config/opencode/opencode.jsonc` geladen und gilt in allen Projekten (kann projekt-lokal überschrieben werden). Definiert u.a. Modell, Server-Port, LSP, Provider und alle weiteren Optionen — auskommentiert dokumentiert. |
| `tui.json` | Konfiguration des Terminal User Interface. Registriert ein oder mehrere Plugins, die die Terminal-Benutzeroberfläche erweitern. Wird normalerweise global unter `~/.config/opencode/tui.json` verwaltet, folgt aber der gleichen Merge-Logik wie `opencode.jsonc` — eine lokale `./tui.json` im Projekt-Root überschreibt oder ergänzt die globale. Kann also auch projektspezifisch für eigene TUI-Änderungen genutzt werden. |
| `opencode-local-override.jsonc` | Template für Projekt-spezifische Overrides. Kopierst du als `opencode.jsonc` in dein Projekt-Root und passt sie an — überschreibt/addiert Einstellungen zur globalen Konfiguration (MCPs, Tools, Permissions, Modell, Agents, Instructions). |
| `.opencode/` | Enthält alle Erweiterungen: `agents/`, `commands/`, `skills/`, `tools/`, `plugins/`, `tui/` |
| `mcp/` (in `.opencode/`) | Ist bewusst ein Git-Submodul mit externen MCP-Servern. Die Details zu MCP würden den Rahmen dieser Dokumentation sprengen, sie sind bewusst ausgelagert. Empfehlung: später forken und eigene MCPs pflegen. |
| `reference/` | Vollständige JSON-Schemas — `reference_opencode.jsonc` und `reference_tui.jsonc`. Nicht perfekt aktuell, aber die vollständige JSON-Struktur. |
| `install-scripts/` | `install-environment.sh` und `scaffold-new-project.sh` |

Jedes File, ob `.jsonc` oder `.md`, ist mit Docstrings versehen und dient der Dokumentation. 

---

## Neues Projekt aufsetzen

### `install-scripts/scaffold-new-project.sh`

Das Skript scaffoldet eine frische OpenCode-Projektstruktur in einem beliebigen Zielverzeichnis:

```bash
./install-scripts/scaffold-new-project.sh ~/mein-projekt
```

Es erzeugt im Ziel:

1. **`opencode.jsonc`** — Minimale Projekt-Config mit `$schema`-URL und auskommentierten Beispielen (`model`, `instructions`).
2. **`AGENTS.md`** — Template mit Platzhaltern für Sprache, Konventionen, Testing und Regeln.
3. **`.opencode/`** — mit `agents/`, `commands/`, `skills/` und `.gitkeep`-Dateien, damit Git leere Ordner tracked.

Bestehende Dateien werden nicht überschrieben.

### `opencode-local-override.jsonc`

Diese Datei dient hier nur als Referenz. Du kopierst sie letztendlich in dein eigenes Projekt und benennst sie um:

```bash
cp opencode-local-override.jsonc ~/dein/projekt/opencode.jsonc
```

Keys, die du im Override **nicht** setzt, bleiben aus der globalen Config erhalten. Du musst also nicht die gesamte Config duplizieren — nur das, was du ändern willst.

---

## OpenCode-Konventionen

### Agents

- **Format:** Markdown-Dateien in `.opencode/agents/<name>.md` mit **YAML-Frontmatter** (zwischen `---`).
- **Frontmatter-Felder:** `description` (required), `mode` (primary/subagent/all), `model`, `temperature`, `permission`, `prompt`, `steps`, `disable`, `hidden`, `color`, `top_p`
- **Body:** Der System-Prompt des Agenten.
- **Benennung:** Dateiname entspricht dem Agent-Namen.

### Commands

- **Format:** Markdown-Dateien in `.opencode/commands/<name>.md` mit **YAML-Frontmatter**.
- **Frontmatter-Felder:** `description`, `agent`, `model`, `subtask`
- **Body:** Nutzt `$ARGUMENTS`, `$1`, `$2`, …, `` !`cmd` `` und `@path/to/file` als Platzhalter.
- **Benennung:** Dateiname entspricht dem Command-Namen.

### Skills

- **Format:** `SKILL.md` in `.opencode/skills/<name>/` mit **YAML-Frontmatter**.
- **Frontmatter-Felder:** `name` (required, muss Directory-Namen matchen, lowercase alphanumeric + single hyphens, 1–64 Zeichen), `description` (required, 1–1024 Zeichen), `license`, `compatibility`, `metadata`
- **Body:** Die eigentliche Skill-Anleitung.

### Tools

- **Format:** TypeScript-Module in `.opencode/tools/`, die `tool()` aus `@opencode-ai/plugin` verwenden.
- **Struktur:**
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

- **Format:** TypeScript-Module in `.opencode/plugins/` mit **benanntem Export** vom Typ `Plugin`.
- Plugins bündeln mehrere Tools unter einem Namen.
- **Struktur:**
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

- **Format:** TypeScript-Module in `.opencode/tui/` mit Zugriff auf die `TuiPlugin`-API.
- Können Keymaps registrieren, Command-Palette-Einträge hinzufügen und SolidJS-Komponenten rendern (`createComponent`).
- Nutzen den TUI-Kontext für Dialoge, Benachrichtigungen, Datei-Watching und Shell-Integration.

### Allgemein

- **Sprache:** Inhalte sind auf **Deutsch** verfasst.
- **Module:** ES Modules (`import`/`export`).
- **Typisierung:** TypeScript mit strikten Typannotationen.
- **Referenzdateien:** `example.*`-Dateien dienen als Vorlagen und sind nicht aktiv.

---

## Tool-System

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
- **Agent-spezifische Einschränkungen** überschreiben globale Einstellungen — jeder Agent kann eigene `permission`-/`tools`-Regeln haben.
- Letzte passende Regel gewinnt (Last-Match-Wins).

### Priorität bei Namenskollisionen

Custom Tools **überschreiben** Built-in-Tools bei gleichem Namen. Ein eigenes `.opencode/tools/bash.ts` ersetzt also das eingebaute `bash`-Tool.

### Für die KI sind alle Tools gleich

Built-in, Custom, Plugin und MCP — die KI sieht nur `name`, `description` und ein JSON-Parameterschema. Wo der Code ausgeführt wird, ist für den Agenten transparent.

Aus Sicht des LLM sind Tools und MCP-Server also im Kern das Gleiche — beide erscheinen als `name`, `description` und JSON-Parameterschema. Der Unterschied liegt ausschließlich in der Schnittstelle:

| | Tool (.ts) | MCP-Server |
|---|---|---|
| Ausführung | Lokal als JS-Code | Externer Serverprozess |
| Gut für | CI/Testing (schnell, kein Netzwerk) | CD/Infrastruktur (zentrale Dienste) |
| Deployment | In `.opencode/tools/` ablegen | Via `mcp`-Config einbinden |

---

## Referenzdateien

### `reference/reference_opencode.jsonc`

Das vollständige JSON-Schema (Draft 2020-12) mit allen konfigurierbaren Eigenschaften: Shell, Loglevel, Server, Commands, Skills, Referenzen, File-Watcher, Snapshots, Plugins, Provider, MCP-Server, LSP, Formatter, Berechtigungen (`permission`), Tool-Output, Kontext-Kompaktierung (`compaction`), experimentelle Features und mehr.

### `reference/reference_tui.jsonc`

Das vollständige Schema für `tui.json` mit allen konfigurierbaren Tastaturkürzeln und Theme-Optionen.

Diese Referenzdateien sind nicht perfekt aktuell und dienen lediglich als Referenz, wenn man Fehler in der eigenen JSONC-Struktur debuggen will. Da sie sehr Context-Heavy sind (1000+ Zeilen), werden sie bewusst nicht aktiv geladen. Die Originalquellen sind die offiziellen Schemas unter `https://opencode.ai/config.json` und `https://opencode.ai/tui.json`.

---

## Technologie-Stack

| Technologie | Rolle |
|---|---|
| TypeScript | Plugin-/Tool-/TUI-Code |
| JSONC | Konfiguration & Schemas |
| Markdown + YAML | Agenten, Commands, Skills |
| SolidJS | TUI-Komponenten |
| @opencode-ai/plugin | Plugin-SDK |
| Zod | Schema-Validierung (Tool-Args) |
| Node.js | Runtime |
