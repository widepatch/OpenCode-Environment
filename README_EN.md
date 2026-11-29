# OpenCode-Environment

- [Overview](#overview)
- [Quickstart](#quickstart)
- [Before you read on](#before-you-read-on)
- [Global vs. Local — what you need to understand](#global-vs-local--what-you-need-to-understand)
- [Installation](#installation)
- [Project structure](#project-structure)
- [Setting up a new project](#setting-up-a-new-project)
- [OpenCode conventions](#opencode-conventions)
- [Tool system](#tool-system)
- [Reference files](#reference-files)
- [Technology stack](#technology-stack)

---

## Overview

A project for learning about and setting up an OpenCode environment (`opencode.ai`) — it loads agents, tools, skills, MCP servers, and configuration.

In theory, this repository works cross-platform, but it was built for Linux. That said, it explains very well — including for Mac and Windows users — how to use and configure OpenCode properly. This applies in particular to the project-specific local `.opencode/` directory structure.

The `.sh` scripts are written for Linux environments, but they can be reproduced manually by users on any operating system. Their sole purpose is to automate installing the environment on your own system.

The scripts themselves also serve as documentation. I recommend following this README step by step. It links to all the relevant files. Every file — whether `.jsonc`, `.sh`, or `.md` — is annotated with docstrings and doubles as documentation.

Reading through and digesting all the files takes roughly 30–60 minutes. I've done my best to explain everything as simply as possible.

---

## Quickstart

See **[QUICKSTART.md](QUICKSTART.md)** for the minimal installation instructions.

In short:

```bash
git clone https://github.com/widepatch/OpenCode-Environment.git
cd OpenCode-Environment
./install-scripts/install-environment.sh
```

The script installs the environment into `~/.opencode-env/` and creates a symlink. At the end, it prints the required environment variable:

```bash
export OPENCODE_CONFIG_DIR="$HOME/.opencode-env/.opencode"
```

---

## Before you read on

Think of this repository as base scaffolding for an OpenCode agent environment that you can extend as much as you like. That's why I recommend forking this repo right from the start, since it then becomes part of your own documentation:

```bash
gh repo fork widepatch/OpenCode-Environment --clone
```

I strongly encourage everyone to read the official documentation at https://opencode.ai/docs/config/ (about 10 minutes of reading time). It covers exactly everything you need to know in order to understand this repository.

Beyond that, it's worth understanding the basics of agentic engineering. Even though this is primarily about agents and not vector databases — if you know what an LLM, a vector database, and an embedding model are, you'll understand where all of this can go. The end goal is to move away from vibe coding and truly understand how LLMs work.

The IBM videos on agentic engineering were a particular source of inspiration — they show excellently how to equip agents with the right tools. Equally interesting is the Google whitepaper *"The New SDLC With Vibe Coding"* (Addy Osmani et al.), which describes agentic engineering as a disciplined development approach: away from quick "vibe coding" prototypes, toward systematic workflows in which LLMs work as semi-autonomous agents under strict constraints, automated tests, and human guidance.

Ultimately, it comes down to using every token efficiently. OpenCode is my favorite among open-source coding agents because it's so modular — plugins, extensions, you really can do anything you want with it.

---

## Global vs. Local — what you need to understand

Here's the crux: OpenCode distinguishes between **global** and **local** configuration.

**Global** = `~/.config/opencode/`  
This is your system-wide OpenCode configuration. It applies to all projects on your machine.

**Local** = `./opencode.jsonc` + `./.opencode/` in the project root  
This is your project-specific configuration. It lives in the root of each of your projects.

When you start OpenCode in the terminal, it traverses upward through the filesystem starting from the current project root `./`, loading all configuration files it finds along the way.

The local `./` configuration files — `opencode.jsonc` and/or `.opencode/` — are then **merged** with the global configuration. In other words, the global settings in `~/.config/opencode/` are **supplemented** or **overridden** by the local config.

The merge precedence (later sources override earlier ones):

```
1. Remote      (.well-known/opencode)
2. Global      (~/.config/opencode/opencode.jsonc) ← this environment
3. Project     (./opencode.jsonc)                   ← your project overrides
4. .opencode   (./.opencode/)                       ← local extensions
```

By default, OpenCode loads the following at startup:

```
.opencode/         and the subdirectories inside it (agents, commands, skills, …)
opencode.json(c)   in the respective directory
```

In plain terms: this repository represents the **global** configuration under `~/.config/opencode/`. Your own projects only use the minimal local structure:

```
AGENTS.md
opencode.jsonc
.opencode/
  agents/
  commands/
  skills/
```

And that is also my personal best practice: **Anything that applies across projects belongs in Global. Anything that is project-specific belongs in Local.** A clean separation saves you redundancy and keeps your projects lean. You install the global environment once and maintain local overrides per project — done.

**Keep in mind:** Everything this repository sets up as global configuration — agents, commands, skills, tools, plugins, TUI plugins, themes — works exactly the same way **locally**. You could copy the `.opencode/` directory and the `.jsonc` files one-to-one into any project, and OpenCode would load them. Global and local differ only in where things are stored (`~/.config/opencode/` vs. `./`), not in what's possible. How this works in detail is documented in the template file `opencode-local-override.jsonc`. It's simply an example `opencode.jsonc` — there you can see how to not only override global settings per project but also explicitly **disable** them (e.g., switch off a global MCP server with `"enabled": false`).

At this point it's important to understand what an agent, a command, and a skill are. If you don't have these basics down yet, I recommend catching up on them first before continuing here.

- **Agent** = a personality (system prompt)
- **Command** = a slash command (e.g., `/deploy`)
- **Skill** = a reusable instruction (`.md` file)
- **Tool vs. MCP** = fundamentally the same thing, just different interfaces — an MCP delivers data from external servers


---

## Installation

### `install-scripts/install-environment.sh`

Installs this repository as a central, system-wide OpenCode environment into `~/.opencode-env/`.

The script works in five steps:

1. **Clone / update** — Clones the repository into `~/.opencode-env/`. If it already exists, an interactive `git pull` is offered.
2. **Submodules + npm install** — Initializes Git submodules and installs npm dependencies for MCP servers and the plugin SDK.
3. **Symlink opencode.jsonc** — Creates `~/.config/opencode/opencode.jsonc` → `~/.opencode-env/opencode.jsonc`. If a config already exists, you're asked interactively: keep the old config? If so, the new one is saved as `.new` (with a changelog), and you can compare the two yourself using `diff`.
4. **Symlink tui.json** — Links `~/.config/opencode/tui.json` → `~/.opencode-env/tui.json` (interactive, but doesn't abort on failure).
5. **Final info** — Displays the `OPENCODE_CONFIG_DIR` line for your shell RC file and the path to the override template.

```bash
./install-scripts/install-environment.sh
```

To update, simply run the script again — it detects the existing directory and only performs updates.

### Copying the `.opencode/` directory

Normally, this repository is cloned into `~/.opencode-env/` via `install-environment.sh` and wired up globally via symlinks. If you'd rather adopt the `.opencode/` directory directly into an individual project, you can also copy it manually:

```bash
cp -r .opencode/ <path/to/repo>/
```

This is useful when you want to equip your own environment with project-specific plugins and tools. In practice, you copy the directory to the target, throw out everything you don't need, and start developing your own agents, skills, and tools there.

---

## Project structure

| File / directory | Description |
|---|---|
| `opencode.jsonc` | Global OpenCode configuration. Loaded via symlink as `~/.config/opencode/opencode.jsonc` and applies to all projects (can be overridden per project locally). Defines, among other things, the model, server port, LSP, providers, and all other options — documented with inline comments. |
| `tui.json` | Terminal User Interface configuration. Registers one or more plugins that extend the terminal UI. Normally managed globally under `~/.config/opencode/tui.json`, but follows the same merge logic as `opencode.jsonc` — a local `./tui.json` in the project root overrides or supplements the global one. So it can also be used per project for your own TUI customizations. |
| `opencode-local-override.jsonc` | Template for project-specific overrides. Copy it as `opencode.jsonc` into your project root and adapt it — it overrides/adds settings on top of the global configuration (MCPs, tools, permissions, model, agents, instructions). |
| `.opencode/` | Contains all extensions: `agents/`, `commands/`, `skills/`, `tools/`, `plugins/`, `tui/` |
| `mcp/` (inside `.opencode/`) | Deliberately a Git submodule containing external MCP servers. The details of MCP would go beyond the scope of this documentation, so they are intentionally kept separate. Recommendation: fork it later and maintain your own MCPs. |
| `reference/` | Complete JSON schemas — `reference_opencode.jsonc` and `reference_tui.jsonc`. Not perfectly up to date, but the complete JSON structure. |
| `install-scripts/` | `install-environment.sh` and `scaffold-new-project.sh` |

Every file, whether `.jsonc` or `.md`, is annotated with docstrings and serves as documentation.

---

## Setting up a new project

### `install-scripts/scaffold-new-project.sh`

This script scaffolds a fresh OpenCode project structure into any target directory:

```bash
./install-scripts/scaffold-new-project.sh ~/my-project
```

It creates the following in the target directory:

1. **`opencode.jsonc`** — Minimal project config with a `$schema` URL and commented-out examples (`model`, `instructions`).
2. **`AGENTS.md`** — Template with placeholders for language, conventions, testing, and rules.
3. **`.opencode/`** — With `agents/`, `commands/`, `skills/` and `.gitkeep` files so Git tracks the empty directories.

Existing files are never overwritten.

### `opencode-local-override.jsonc`

This file only serves as a reference here. Ultimately, you copy it into your own project and rename it:

```bash
cp opencode-local-override.jsonc ~/your/project/opencode.jsonc
```

Keys you **don't** set in the override are inherited from the global config. So you don't need to duplicate the entire config — only what you want to change.

---

## OpenCode conventions

### Agents

- **Format:** Markdown files in `.opencode/agents/<name>.md` with **YAML frontmatter** (between `---`).
- **Frontmatter fields:** `description` (required), `mode` (primary/subagent/all), `model`, `temperature`, `permission`, `prompt`, `steps`, `disable`, `hidden`, `color`, `top_p`
- **Body:** The agent's system prompt.
- **Naming:** The file name matches the agent name.

### Commands

- **Format:** Markdown files in `.opencode/commands/<name>.md` with **YAML frontmatter**.
- **Frontmatter fields:** `description`, `agent`, `model`, `subtask`
- **Body:** Uses `$ARGUMENTS`, `$1`, `$2`, …, `` !`cmd` `` and `@path/to/file` as placeholders.
- **Naming:** The file name matches the command name.

### Skills

- **Format:** `SKILL.md` in `.opencode/skills/<name>/` with **YAML frontmatter**.
- **Frontmatter fields:** `name` (required, must match the directory name, lowercase alphanumeric + single hyphens, 1–64 characters), `description` (required, 1–1024 characters), `license`, `compatibility`, `metadata`
- **Body:** The actual skill instructions.

### Tools

- **Format:** TypeScript modules in `.opencode/tools/` that use `tool()` from `@opencode-ai/plugin`.
- **Structure:**
  ```ts
  import { tool } from "@opencode-ai/plugin"
  export default tool({
    description: "Description of the tool",
    args: {
      param: tool.schema.number().describe("Description"),
    },
    async execute({ param }) {
      return String(param)
    },
  })
  ```
- Args are defined with a Zod-like schema (`tool.schema`).
- `execute()` returns a string.

### Plugins

- **Format:** TypeScript modules in `.opencode/plugins/` with a **named export** of type `Plugin`.
- Plugins bundle multiple tools under a single name.
- **Structure:**
  ```ts
  import { type Plugin, tool } from "@opencode-ai/plugin"
  export const MyPlugin: Plugin = async () => {
    return {
      tool: {
        toolName: tool({ /* ... */ })
      }
    }
  }
  ```

### TUI plugins

- **Format:** TypeScript modules in `.opencode/tui/` with access to the `TuiPlugin` API.
- They can register keymaps, add command palette entries, and render SolidJS components (`createComponent`).
- They use the TUI context for dialogs, notifications, file watching, and shell integration.

### General

- **Language:** Content is written in **German**.
- **Modules:** ES modules (`import`/`export`).
- **Typing:** TypeScript with strict type annotations.
- **Reference files:** `example.*` files serve as templates and are not active.

---

## Tool system

OpenCode loads tools from **four sources** into a single list:

| Source | Description |
|---|---|
| **Built-in** | Baked into the CLI binary (e.g., `bash`, `read`, `write`, `edit`, `webfetch`) |
| **Custom tools** | `.ts` files in `.opencode/tools/` and `~/.config/opencode/tools/` |
| **Plugins** | `tool` exports from `.opencode/plugins/*.ts` |
| **MCP** | Tools from external MCP servers, prefixed with `<server>_` (e.g., `sentry_list-issues`) |

### Filtering and permissions

- **The `permission` config** (`opencode.json`) uses glob patterns to control which tools are allowed (`allow`), forbidden (`deny`), or require confirmation (`ask`).
- **The `tools` config** (deprecated) turns tools on/off globally or per agent (`true`/`false`).
- **Agent-specific restrictions** override global settings — each agent can have its own `permission`/`tools` rules.
- The last matching rule wins (last-match-wins).

### Priority on name collisions

Custom tools **override** built-in tools with the same name. So a custom `.opencode/tools/bash.ts` replaces the built-in `bash` tool.

### As far as the AI is concerned, all tools are equal

Built-in, custom, plugin, or MCP — the AI only sees `name`, `description`, and a JSON parameter schema. Where the code executes is transparent to the agent.

From the LLM's perspective, tools and MCP servers are therefore fundamentally the same thing — both appear as `name`, `description`, and a JSON parameter schema. The difference lies solely in the interface:

| | Tool (.ts) | MCP server |
|---|---|---|
| Execution | Locally as JS code | External server process |
| Good for | CI/testing (fast, no network) | CD/infrastructure (central services) |
| Deployment | Place in `.opencode/tools/` | Wire up via the `mcp` config |

---

## Reference files

### `reference/reference_opencode.jsonc`

The complete JSON schema (Draft 2020-12) with all configurable properties: shell, log level, server, commands, skills, references, file watcher, snapshots, plugins, providers, MCP servers, LSP, formatters, permissions (`permission`), tool output, context compaction (`compaction`), experimental features, and more.

### `reference/reference_tui.jsonc`

The complete schema for `tui.json` with all configurable keyboard shortcuts and theme options.

These reference files are not perfectly up to date and are only meant as a reference when debugging errors in your own JSONC structure. Because they are very context-heavy (1000+ lines), they are deliberately not loaded actively. The original sources are the official schemas at `https://opencode.ai/config.json` and `https://opencode.ai/tui.json`.

---

## Technology stack

| Technology | Role |
|---|---|
| TypeScript | Plugin/tool/TUI code |
| JSONC | Configuration & schemas |
| Markdown + YAML | Agents, commands, skills |
| SolidJS | TUI components |
| @opencode-ai/plugin | Plugin SDK |
| Zod | Schema validation (tool args) |
| Node.js | Runtime |
