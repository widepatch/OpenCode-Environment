import { createComponent } from "solid-js"
import { spawn } from "node:child_process"
import { statSync, watch } from "node:fs"
import path from "node:path"
import { pathToFileURL } from "node:url"

import type { TuiPlugin, TuiPluginApi, TuiPromptInfo, TuiPromptRef } from "@opencode-ai/plugin/tui"

let promptRef: TuiPromptRef | undefined

type Attached = { file: string; partIndex: number; mention: string }
let attached: Attached | undefined

function projectRoot(api: TuiPluginApi): string {
  const { worktree, directory } = api.state.path
  if (worktree && worktree !== "/") return worktree
  return directory || process.cwd()
}

function runNvimInline(api: TuiPluginApi, args: string[]): Promise<void> {
  const renderer = api.renderer
  renderer.suspend()
  renderer.currentRenderBuffer.clear()
  return new Promise<void>((resolve) => {
    const done = () => {
      setTimeout(() => {
        try {
          renderer.currentRenderBuffer.clear()
          renderer.resume()
          renderer.requestRender()
        } finally {
          resolve()
        }
      }, 300)
    }
    const child = spawn("nvim", args, {
      cwd: projectRoot(api),
      stdio: ["inherit", "inherit", "inherit"],
    })
    child.on("error", () => {
      api.ui.toast({ title: "nvim", message: "nvim nicht gefunden", variant: "error" })
      done()
    })
    child.on("exit", done)
  })
}

function runNvim(api: TuiPluginApi, args: string[]): Promise<void> {
  const root = projectRoot(api)
  return new Promise<void>((resolve) => {
    const done = () => resolve()
    const start = Date.now()
    const child = spawn("foot", ["-t", "nvim", "nvim", ...args], {
      cwd: root,
      stdio: ["ignore", "ignore", "ignore"],
    })
    child.on("error", () => {
      api.ui.toast({ title: "nvim", message: "foot nicht verfügbar — öffne im Terminal", variant: "error" })
      void runNvimInline(api, args).then(done)
    })
    child.on("exit", (code) => {
      if (code !== 0 && Date.now() - start < 1500) {
        api.ui.toast({ title: "nvim", message: "foot-Fenster fehlgeschlagen — öffne im Terminal", variant: "error" })
        void runNvimInline(api, args).then(done)
      } else {
        done()
      }
    })
  })
}

function isFile(file: string): boolean {
  try {
    return statSync(file).isFile()
  } catch {
    return false
  }
}

function attachFile(api: TuiPluginApi, file: string) {
  const ref = promptRef
  if (!ref || !isFile(file)) {
    api.ui.toast({
      title: "nvim",
      message: ref ? "Datei nicht gefunden" : "Kein Prompt geöffnet",
      variant: "error",
    })
    return
  }
  const root = projectRoot(api)
  const rel = path.relative(root, file).split(path.sep).join("/")
  const mention = `@${rel}`
  const current = ref.current
  const parts = current?.parts ?? []
  const existing = attached && attached.file === file ? attached : undefined

  let input = current?.input ?? ""
  if (existing) {
    input = stripMention(input, existing.mention)
  }
  input = input.trim()
  const start = input.length > 0 ? input.length + 1 : 0
  const appended = `${input}${input ? " " : ""}${mention}`
  const filePart = {
    type: "file",
    mime: "text/plain",
    filename: rel,
    url: pathToFileURL(file).href,
    source: {
      type: "file",
      path: rel,
      text: { start, end: start + mention.length, value: mention },
    },
  }

  const info: TuiPromptInfo = {
    input: appended,
    parts: existing
      ? parts.map((part, index) => (index === existing.partIndex ? filePart : part))
      : [...parts, filePart],
  }
  ref.set(info)
  const partIndex = existing ? existing.partIndex : info.parts.length - 1
  attached = { file, partIndex, mention }
  api.ui.toast({
    title: "nvim",
    message: existing ? `Aktualisiert: ${rel}` : `Angehängt: ${rel}`,
    variant: "success",
  })
}

function stripMention(input: string, mention: string): string {
  const index = input.lastIndexOf(mention)
  if (index === -1) return input
  const before = input.slice(0, index).trimEnd()
  const after = input.slice(index + mention.length).trimStart()
  return `${before}${before && after ? " " : ""}${after}`.trim()
}

function fileSignature(file: string): string | undefined {
  try {
    const stat = statSync(file)
    return `${stat.mtimeMs}:${stat.size}`
  } catch {
    return undefined
  }
}

function watchFile(api: TuiPluginApi, file: string, onChange: () => void): () => void {
  let last = fileSignature(file)
  let watcher: ReturnType<typeof watch> | undefined
  try {
    watcher = watch(file, () => {
      const now = fileSignature(file)
      if (now !== undefined && now !== last) {
        last = now
        onChange()
      }
    })
  } catch {
    // Datei existiert noch nicht; das Polling übernimmt das Erkennen des ersten Speicherns
  }
  const poll = setInterval(() => {
    const now = fileSignature(file)
    if (now !== undefined && now !== last) {
      last = now
      onChange()
    }
  }, 400)
  return () => {
    try {
      watcher?.close()
    } catch {
      // watcher bereits geschlossen
    }
    clearInterval(poll)
  }
}

function openInNvimAndTrack(api: TuiPluginApi, files: string[]) {
  if (files.length === 0) {
    void runNvim(api, [])
    return
  }
  const target = files[0]
  const stopWatching = watchFile(api, target, () => attachFile(api, target))
  void runNvim(api, files).then(() => {
    stopWatching()
    if (isFile(target)) attachFile(api, target)
  })
}

function openAndAttach(api: TuiPluginApi) {
  api.ui.dialog.replace(() =>
    createComponent(api.ui.DialogPrompt, {
      title: "nvim — Datei anhängen",
      placeholder: "Pfad relativ zum Projekt (leer = neue Datei)",
      value: "",
      onConfirm: (value: string) => {
        api.ui.dialog.clear()
        const root = projectRoot(api)
        const name = value.trim()
        const file = name ? path.resolve(root, name) : path.join(root, `nvim-${Date.now()}.md`)
        openInNvimAndTrack(api, [file])
      },
      onCancel: () => api.ui.dialog.clear(),
    }),
  )
}

function handleShellNvim(api: TuiPluginApi, command: string) {
  const root = projectRoot(api)
  const args = command
    .slice("nvim".length)
    .trim()
    .split(/\s+/)
    .filter((arg) => arg && !arg.startsWith("-"))
  const files = args.map((arg) => path.resolve(root, arg))
  openInNvimAndTrack(api, files)
}

const tui: TuiPlugin = async (api) => {
  const session = api.client.session
  const originalShell = session.shell.bind(session)
  session.shell = ((parameters: Parameters<typeof session.shell>[0]) => {
    try {
      const command = parameters?.command?.trim() ?? ""
      if (command === "nvim" || command.startsWith("nvim ")) {
        handleShellNvim(api, command)
        return Promise.resolve({ data: {} })
      }
    } catch {
      // fall through to the real shell handler
    }
    return originalShell(parameters)
  }) as unknown as typeof session.shell

  api.slots.register({
    slots: {
      session_prompt(props) {
        return createComponent(api.ui.Prompt, {
          sessionID: props.session_id,
          visible: props.visible,
          disabled: props.disabled,
          onSubmit: props.on_submit,
          right: createComponent(api.ui.Slot, {
            name: "session_prompt_right",
            session_id: props.session_id,
          }),
          ref: (ref: TuiPromptRef | undefined) => {
            props.ref?.(ref)
            promptRef = ref
          },
        })
      },
      home_prompt(props) {
        return createComponent(api.ui.Prompt, {
          ref: (ref: TuiPromptRef | undefined) => {
            props.ref?.(ref)
            promptRef = ref
          },
          right: createComponent(api.ui.Slot, { name: "home_prompt_right" }),
        })
      },
    },
  })

  api.keymap.registerLayer({
    commands: [
      {
        name: "nvim.attach",
        title: "Datei in nvim-Fenster schreiben und anhängen",
        desc: "Öffnet nvim in einem eigenen Fenster; jeder Speichern-Vorgang hängt die Datei an",
        category: "nvim",
        namespace: "palette",
        slashName: "nvim",
        run: () => openAndAttach(api),
      },
    ],
    bindings: [],
  })
}

export default { id: "nvim-attach", tui }
