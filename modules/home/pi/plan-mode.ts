import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const readOnlyTools = new Set(["read", "grep", "find", "ls"]);

export default function (pi: ExtensionAPI) {
  let previousTools: string[] | undefined;

  pi.registerCommand("plan", {
    description: "Toggle read-only planning mode",
    handler: async (_args, ctx) => {
      await ctx.waitForIdle();
      if (previousTools !== undefined) {
        pi.setActiveTools(previousTools);
        previousTools = undefined;
        ctx.ui.setStatus("plan-mode", undefined);
        ctx.ui.notify("Plan mode off. Normal tools restored.", "info");
        return;
      }

      previousTools = pi.getActiveTools();
      pi.setActiveTools(pi.getAllTools().map(({ name }) => name).filter((name) => readOnlyTools.has(name)));
      ctx.ui.setStatus("plan-mode", "PLAN · read-only");
      ctx.ui.notify("Plan mode on. Use /plan again before asking Pi to implement.", "info");
    },
  });

  // Also gate tool calls in case another extension changes the active tools.
  pi.on("tool_call", (event) => {
    if (previousTools !== undefined && !readOnlyTools.has(event.toolName)) {
      return { block: true, reason: "Plan mode only allows read-only tools." };
    }
  });

  pi.on("before_agent_start", (event) => {
    const { sections } = event.systemPromptOptions;
    if (previousTools === undefined) {
      delete sections.plan_mode;
      return;
    }
    sections.plan_mode = "Plan mode is active. Explore with read-only tools, ask clarifying questions if needed, and propose a concrete plan with verification steps. Do not implement the plan or modify files. Wait for the user to exit plan mode and explicitly request implementation.";
  });
}
