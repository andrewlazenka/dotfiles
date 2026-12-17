/**
 * Auto-names sessions from the work being done, like Codex/ChatGPT titles.
 *
 * As the first agent run settles, asks a small model for a short title
 * based on the opening user prompt and the assistant's reply, then calls
 * pi.setSessionName(). Pi shows the name in the terminal title
 * ("π - <name> - <cwd>") and in the /resume picker.
 *
 * - Never overwrites a name you set yourself (/name, --name).
 * - /autoname or Ctrl+N regenerates the title from the conversation so far.
 */

import type { UserMessage } from "@earendil-works/pi-ai";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

// Cheap, fast models to try first (same provider as the active model), then fall back to the active model.
const PREFERRED_MODELS = [
	// Anthropic (claude-code)
	"claude-haiku-5-5",
	"claude-haiku-4-5-20251001",
	"claude-haiku-4-5",
	// OpenAI (openai-codex)
	"gpt-6-luna",
	"gpt-5.6-luna",
	// OpenRouter: alias that tracks the newest Gemini Flash, then a pinned fallback
	"~google/gemini-flash-latest",
	"google/gemini-3.8-flash",
];
const MAX_CHARS = 4000;
const AUTO_NAME_TIMEOUT_MS = 5000;

const SYSTEM_PROMPT = `You write short titles for coding-agent sessions.
Given the start of a conversation, reply with ONLY a title of 3-6 words that describes the task.
Use sentence case, no quotes, no trailing punctuation, no emoji. Example: Add auto session naming extension`;

type Content = string | Array<{ type: string; text?: string }>;

function textOf(content: Content): string {
	if (typeof content === "string") return content;
	return content
		.filter((c) => c.type === "text" && c.text)
		.map((c) => c.text)
		.join("\n");
}

function transcript(ctx: ExtensionContext): string {
	const parts: string[] = [];
	for (const entry of ctx.sessionManager.getBranch()) {
		if (entry.type !== "message") continue;
		const msg = entry.message as { role?: string; content?: Content };
		if (msg.role !== "user" && msg.role !== "assistant") continue;
		const text = textOf(msg.content ?? "").trim();
		if (text) parts.push(`${msg.role.toUpperCase()}: ${text}`);
		if (parts.join("\n\n").length > MAX_CHARS) break;
	}
	return parts.join("\n\n").slice(0, MAX_CHARS);
}

function pickModel(ctx: ExtensionContext) {
	const active = ctx.model;
	if (!active) return undefined;
	for (const id of PREFERRED_MODELS) {
		const m = ctx.modelRegistry.find(active.provider, id);
		if (m) return m;
	}
	return active;
}

function cleanTitle(raw: string): string {
	return raw
		.split("\n")
		.map((l) => l.trim())
		.find(Boolean)
		?.replace(/^(title:\s*)/i, "")
		.replace(/^["'`*]+|["'`*.]+$/g, "")
		.trim()
		.slice(0, 60) ?? "";
}

async function generateTitle(ctx: ExtensionContext, signal?: AbortSignal): Promise<string | undefined> {
	const model = pickModel(ctx);
	const convo = transcript(ctx);
	if (!model || !convo) return undefined;

	const message: UserMessage = {
		role: "user",
		content: [{ type: "text", text: `<conversation>\n${convo}\n</conversation>\n\nTitle:` }],
		timestamp: Date.now(),
	};
	const response = await ctx.modelRegistry.complete(model, { systemPrompt: SYSTEM_PROMPT, messages: [message] }, { signal });
	if (response.stopReason === "aborted" || response.stopReason === "error") return undefined;
	const title = cleanTitle(textOf(response.content as Content));
	return title || undefined;
}

export default function (pi: ExtensionAPI) {
	let inFlight = false;

	const autoName = async (ctx: ExtensionContext, force = false) => {
		if (inFlight) return;
		if (!force && pi.getSessionName()) return;
		inFlight = true;
		let timer: ReturnType<typeof setTimeout> | undefined;
		try {
			const controller = force ? undefined : new AbortController();
			const generation = generateTitle(ctx, controller?.signal);
			const title = controller
				? await Promise.race([
					generation,
					new Promise<undefined>((resolve) => {
						timer = setTimeout(() => {
							resolve(undefined);
							controller.abort();
						}, AUTO_NAME_TIMEOUT_MS);
					}),
				])
				: await generation;
			// Re-check: the user may have named the session while we waited.
			if (title && (force || !pi.getSessionName())) pi.setSessionName(title);
			return title;
		} catch {
			// Naming is best-effort; never disrupt the session.
		} finally {
			clearTimeout(timer);
			inFlight = false;
		}
	};

	pi.on("agent_settled", async (event, ctx) => {
		if (event.aborted || !ctx.hasUI) return;
		// Pi publishes the terminal's `done` status after settled handlers finish.
		// Renaming later would re-send `done` with a new message and can chime again.
		await autoName(ctx);
	});

	const description = "Regenerate the session name from the conversation";
	const regenerateName = async (ctx: ExtensionContext) => {
		const title = await autoName(ctx, true);
		ctx.ui.notify(title ? `Session named: ${title}` : "Could not generate a session name", title ? "info" : "error");
	};

	pi.registerCommand("autoname", {
		description,
		handler: (_args, ctx) => regenerateName(ctx),
	});
	pi.registerShortcut("ctrl+n", { description, handler: regenerateName });
}
