# EVALUATION & GOAL — Project-Dir und Provisioning

Ziel: Das OpenCode-Environment-Repo so nutzen, dass ich in **beliebigem Projekt-X**
eine konsistente OpenCode-Umgebung habe — mit MCP-Servern, Tools, Konfiguration.

---

## Zwei Grundansätze

### A) Global Install (One Clone)

Einmal clonen, z.B. nach `~/.opencode-env/`. OpenCode weiss wo es liegt.

```
~/Projects/projekt-a/     ← opencode liest ~/.opencode-env/opencode.jsonc
~/Projects/projekt-b/     ← opencode liest ~/.opencode-env/opencode.jsonc
```

| Pro | Contra |
|---|---|
| Kein Clone pro Projekt | Globale Config = gleiche MCPs/Tools überall |
| Einmal aufsetzen | Weniger flexibel (projekt-spezifische MCPs schwieriger) |
| Kein `.gitignore`-Eintrag nötig | Pfade zu Submodulen müssen absolut sein |

### B) Per-Project Clone (Provisioning)

In jedes Projekt clonen + per Skript einrichten.

```
~/Projects/projekt-a/
├── OpenCode-Environment/   ← git clone
├── .opencode/
│   └── tools/              ← symlinks oder kopiert
├── opencode.jsonc          ← kopiert/verlinkt
├── .gitignore              ← enthält "OpenCode-Environment/"
└── ...
```

| Pro | Contra |
|---|---|
| Projekt-spezifische MCPs | Clone pro Projekt (Speicher, Wartung) |
| Self-contained (Repo + Config = eine Einheit) | init.sh braucht Logik |
| Andere Entwickler können es mitclonen | `.gitignore`-Eintrag nicht vergessen |

---

## Die Skripte

### `init.sh` (Per-Project)

Was es tun soll:

1. Prüfen ob wir in einem Git-Repo sind
2. `./OpenCode-Environment/` in die `.gitignore` des Projekts eintragen
3. `opencode.jsonc` ins Projektverzeichnis kopieren/symlinken
4. `.opencode/tools/` anlegen (symlinks auf `OpenCode-Environment/.opencode/tools/`)
5. Optional: MCP-Submodule initialisieren (`git submodule update --init`)
6. Optional: `npm install` in jedem MCP-Server ausführen
7. Erfolgsmeldung mit nächsten Schritten

```bash
./OpenCode-Environment/init.sh
```

### `update.sh`

1. `git pull` im OpenCode-Environment
2. Submodule updaten
3. Ggf. `npm install`/`npm run build` in MCPs

---

## Offene Fragen

- **Symlinks oder Kopieren?** Symlinks = Änderungen im Environment landen sofort im Projekt. Kopieren = stabil, aber manuelles Sync.
- **Globale vs. Projekt-spezifische MCPs?** Soll jedes Projekt eigene MCPs haben oder alle die gleichen?
- **Wo liegt das Environment?** `./OpenCode-Environment/` (relativ) oder `/pfad/zum/env/` (absolut)?
- **Submodul oder normaler Clone?** Wenn das Projekt schon ein Git-Repo ist, will ich dann ein Submodul? Oder einfach ignoriert per `.gitignore`?
- **opencode.jsonc** — gibt es einen globalen Config-Pfad den opencode automatisch liest? (`~/.config/opencode/`?)

---

## Nächste Schritte

- [ ] opencode-Doku lesen: Unterstützt opencode einen globalen Config-Pfad?
- [ ] init.sh schreiben (Minimalversion: .gitignore-Eintrag + opencode.jsonc kopieren)
- [ ] Entscheidung A vs. B treffen
- [ ] Test: leeres Projekt, clonen, init.sh ausführen, opencode starten
