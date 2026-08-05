import { type Plugin, tool } from "@opencode-ai/plugin"

export const ExamplePlugin: Plugin = async () => {
  return {
    tool: {
      hello: tool({
        description: "Sagt Hallo",
        args: {},
        async execute() {
          return "Hallo Welt!"
        }
      })
    }
  }
}
