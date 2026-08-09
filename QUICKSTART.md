## Quickstart

```bash
git clone https://github.com/widepatch/OpenCode-Environment.git
cd OpenCode-Environment
./install-scripts/install-environment.sh
```

Das Skript installiert das Environment nach `~/.opencode-env/` und erstellt einen Symlink nach `~/.config/opencode/opencode.jsonc`. Am Ende zeigt es die nötige Umgebungsvariable an, die in die Shell-RC eingetragen werden muss:

```bash
export OPENCODE_CONFIG_DIR="$HOME/.opencode-env/.opencode"
```

Für Updates:
```bash
cd ~/.opencode-env && git pull && git submodule update --init --recursive
```

