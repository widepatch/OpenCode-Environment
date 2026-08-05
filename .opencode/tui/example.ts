import type { TuiPlugin } from "@opencode-ai/plugin/tui"

const tui: TuiPlugin = async (api) => {
  api.keymap.registerLayer({
    commands: [
      {
        name: "example.hello",
        title: "Begrüßung",
        desc: "Zeigt eine Beispiel-Toast-Nachricht an",
        category: "example",
        namespace: "palette",
        slashName: "hello",
        run: () =>
          api.ui.toast({
            title: "example",
            message: "Hallo vom Beispiel-TUI-Plugin!",
            variant: "success",
          }),
      },
    ],
    bindings: [],
  })
}

export default { id: "example", tui }
