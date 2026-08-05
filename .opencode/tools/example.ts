import { tool } from "@opencode-ai/plugin"

export default tool({
  description: "Beispiel-Tool, das zwei Zahlen addiert",
  args: {
    a: tool.schema.number().describe("Erste Zahl"),
    b: tool.schema.number().describe("Zweite Zahl"),
  },
  async execute({ a, b }) {
    return String(a + b)
  },
})
