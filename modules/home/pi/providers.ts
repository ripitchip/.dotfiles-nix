/**
 * litellm (proxy OpenRouter sur llm.tomlab.fr), en plus des providers
 * natifs de Pi. Azure AI Foundry n'a pas besoin d'extension pour son
 * déploiement deepseek-v4-pro : le provider natif "azure" de Pi lit déjà
 * AZURE_OPENAI_API_KEY / AZURE_OPENAI_BASE_URL (voir modules/home/pi.nix) et
 * le connaît nativement (catalogue figé dans @earendil-works/pi-ai). Les
 * déploiements supplémentaires (ex. "-1017") n'y figurent pas et sont
 * déclarés ci-dessous sous un provider séparé "azure-deepseek" plutôt que de
 * remplacer le catalogue "azure" (registerProvider("azure", {models}) écrase
 * *tous* les modèles gpt-* déjà connus de Pi).
 * Les clés embarquent un secret, donc elles sont lues depuis l'environnement
 * au runtime plutôt qu'écrites en dur ici.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const LITELLM_BASE_URL = "https://llm.tomlab.fr/v1";

interface LiteLLMModelEntry {
	id: string;
}

type ModelInput = "text" | "image";

interface ThinkingLevelMap {
	off: string | null;
	minimal: string | null;
	low: string | null;
	medium: string | null;
	high: string | null;
	xhigh: string | null;
	max: string | null;
}

interface ModelMetadata {
	name?: string;
	reasoning?: boolean;
	input?: ModelInput[];
	cost?: { input: number; output: number; cacheRead: number; cacheWrite: number };
	contextWindow?: number;
	maxTokens?: number;
	thinkingLevelMap?: ThinkingLevelMap;
	compat?: Record<string, unknown>;
}

// DeepSeek via OpenRouter accepte reasoning_effort low/medium/high, mais pas
// les niveaux Pi xhigh/max. "minimal" est ramené à "low" pour que les agents
// qui demandent minimal (worker) aient un vrai niveau de raisonnement.
const DEEPSEEK_THINKING: ThinkingLevelMap = {
	// "none" désactive explicitement le raisonnement chez litellm/OpenRouter.
	// Sans cette valeur, Pi n'envoie rien et DeepSeek raisonne par défaut.
	off: "none",
	minimal: "low",
	low: "low",
	medium: "medium",
	high: "high",
	xhigh: null,
	max: null,
};

const DEEPSEEK_COMPAT = {
	requiresReasoningContentOnAssistantMessages: true,
	supportsStrictMode: false,
	supportsMidConvoSystemMessages: true,
};

// /v1/models ne renvoie que des IDs. Ces métadonnées viennent du catalogue
// OpenRouter (contexte, sortie max, tarifs USD par million de tokens). Les
// modèles absents gardent des valeurs prudentes (128 K / 8 K) pour ne pas
// annoncer des limites que le proxy ne tiendrait pas.
const MODEL_METADATA: Record<string, ModelMetadata> = {
	"deepseek-v4.1-flash": {
		name: "DeepSeek V4.1 Flash",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 0.051, output: 0.567, cacheRead: 0.018, cacheWrite: 0 },
		contextWindow: 1_048_576,
		maxTokens: 943_718,
		thinkingLevelMap: DEEPSEEK_THINKING,
		compat: DEEPSEEK_COMPAT,
	},
	"deepseek-v4.1-flash-1017": {
		name: "DeepSeek V4.1 Flash (1017)",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 0.15, output: 0.6, cacheRead: 0.003, cacheWrite: 0 },
		contextWindow: 1_048_576,
		maxTokens: 393_216,
		thinkingLevelMap: DEEPSEEK_THINKING,
		compat: DEEPSEEK_COMPAT,
	},
	"openrouter/deepseek/deepseek-v4-flash": {
		name: "DeepSeek V4 Flash",
		reasoning: true,
		input: ["text"],
		cost: { input: 0.09, output: 0.18, cacheRead: 0.018, cacheWrite: 0 },
		contextWindow: 1_048_576,
		maxTokens: 393_216,
		thinkingLevelMap: DEEPSEEK_THINKING,
		compat: DEEPSEEK_COMPAT,
	},
	"openrouter/deepseek/deepseek-v4-pro": {
		name: "DeepSeek V4 Pro",
		reasoning: true,
		input: ["text"],
		cost: { input: 0.65586, output: 1.5569, cacheRead: 0.21, cacheWrite: 0 },
		contextWindow: 1_048_576,
		maxTokens: 393_216,
		thinkingLevelMap: DEEPSEEK_THINKING,
		compat: DEEPSEEK_COMPAT,
	},
	"openrouter/openai/gpt-6-luna-decisions": {
		name: "OpenAI GPT-6 Luna (decisions)",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 0.1, output: 0.5, cacheRead: 0.01, cacheWrite: 0 },
		contextWindow: 1_050_000,
		maxTokens: 128_000,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
	"openrouter/openai/gpt-6.2-sol": {
		name: "OpenAI GPT-6.2 Sol",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 2, output: 10, cacheRead: 0.1, cacheWrite: 0 },
		contextWindow: 1_050_000,
		maxTokens: 128_000,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
	"openrouter/openai/gpt-6.2-astra": {
		name: "OpenAI GPT-6.2 Astra",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 8, output: 40, cacheRead: 0.4, cacheWrite: 0 },
		contextWindow: 1_050_000,
		maxTokens: 128_000,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
	"openrouter/anthropic/claude-fable-5.2": {
		name: "Anthropic Claude Fable 5.2",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 8, output: 40, cacheRead: 0.2, cacheWrite: 0 },
		contextWindow: 1_000_000,
		maxTokens: 128_000,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
	"openrouter/google/gemini-4-hydrogen": {
		name: "Google Gemini 4 Hydrogen",
		reasoning: true,
		input: ["text", "image"],
		cost: { input: 1.5, output: 7.5, cacheRead: 0.075, cacheWrite: 0 },
		contextWindow: 1_048_576,
		maxTokens: 943_718,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
	"openrouter/upstage/solar-decide": {
		name: "Upstage Solar Decide",
		reasoning: true,
		input: ["text"],
		cost: { input: 0.15, output: 0.6, cacheRead: 0.03, cacheWrite: 0 },
		contextWindow: 524_288,
		maxTokens: 131_072,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
	"openrouter/upstage/solar-decide-flash": {
		name: "Upstage Solar Decide Flash",
		reasoning: true,
		input: ["text"],
		cost: { input: 0.05, output: 0.2, cacheRead: 0.01, cacheWrite: 0 },
		contextWindow: 524_288,
		maxTokens: 131_072,
		thinkingLevelMap: DEEPSEEK_THINKING,
	},
};

const MODEL_METADATA_ALIASES: Record<string, string> = {
	"or-deepseek-v4.1-flash": "deepseek-v4.1-flash",
	"or-deepseek-v4-pro": "openrouter/deepseek/deepseek-v4-pro",
};

function modelDefinition(id: string) {
	const metadata = MODEL_METADATA[MODEL_METADATA_ALIASES[id] ?? id] ?? {};
	return {
		id,
		name: metadata.name ?? id,
		reasoning: metadata.reasoning ?? false,
		input: metadata.input ?? (["text"] as ModelInput[]),
		cost: metadata.cost ?? { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 },
		contextWindow: metadata.contextWindow ?? 128000,
		maxTokens: metadata.maxTokens ?? 8192,
		...(metadata.thinkingLevelMap ? { thinkingLevelMap: metadata.thinkingLevelMap } : {}),
		...(metadata.compat ? { compat: metadata.compat } : {}),
	};
}

// Au démarrage, Pi restaure d'abord les catalogues sans réseau. Un provider
// dont refreshModels() renvoie [] dans ce cas n'a aucun modèle et affiche
// "No models available", même si le réseau est disponible ensuite. On garde
// donc un petit catalogue statique utilisable hors ligne ; il est remplacé par
// /v1/models dès qu'un rafraîchissement réseau a lieu.
const FALLBACK_MODELS = [
	"local-gemma",
	"gpt-6.2-sol",
	"gpt-6.2-astra",
	"gpt-6-luna",
	"or-gemma-4-31b-free",
	"or-nemotron-3-ultra-free",
	"or-nemotron-3.5-super-vl-free",
	"or-deepseek-v4-pro",
	"or-deepseek-v4.1-flash",
].map(modelDefinition);

// Le provider natif "azure" de Pi normalise AZURE_OPENAI_BASE_URL (ajoute
// "/openai/v1" sur un hostname Azure nu) avant d'appeler l'API ; un provider
// enregistré par extension n'a pas ce traitement automatique, donc on le
// reproduit ici pour que "azure-deepseek" accepte la même valeur de secret
// que le provider natif, quelle que soit sa forme.
function normalizeAzureBaseUrl(baseUrl: string): string {
	const trimmed = baseUrl.trim().replace(/\/+$/, "");
	const url = new URL(trimmed);
	const isAzureHost =
		url.hostname.endsWith(".openai.azure.com") ||
		url.hostname.endsWith(".cognitiveservices.azure.com") ||
		url.hostname.endsWith(".ai.azure.com");
	const normalizedPath = url.pathname.replace(/\/+$/, "");
	if (
		isAzureHost &&
		(normalizedPath === "" ||
			normalizedPath === "/" ||
			normalizedPath === "/openai" ||
			normalizedPath === "/openai/v1/responses")
	) {
		url.pathname = "/openai/v1";
		url.search = "";
	}
	return url.toString().replace(/\/+$/, "");
}

export default function (pi: ExtensionAPI) {
	// litellm expose /v1/models (format OpenAI standard), donc le catalogue
	// est découvert dynamiquement plutôt que figé ici.
	pi.registerProvider("litellm", {
		name: "LiteLLM",
		baseUrl: LITELLM_BASE_URL,
		apiKey: "$LITELLM_API_KEY",
		api: "openai-completions",
		compat: {
			// Le proxy litellm expose une API OpenAI-compatible ; on lui envoie
			// reasoning_effort (pas la forme OpenRouter reasoning.effort).
			thinkingFormat: "openai",
			supportsReasoningEffort: true,
			maxTokensField: "max_tokens",
			// DeepSeek refuse un mélange d'outils strict:true et strict:false
			// (Pi marque seulement read/write/edit/bash en strict).
			supportsStrictMode: false,
		},
		models: FALLBACK_MODELS,
		async refreshModels(context) {
			const stored = context.stored?.models;

			// Phase de restauration hors ligne : on réutilise le catalogue persisté
			// s'il existe, sinon on laisse le catalogue statique en place.
			if (!context.allowNetwork) {
				return stored?.length ? stored : undefined;
			}

			try {
				const response = await fetch(`${LITELLM_BASE_URL}/models`, {
					headers: { Authorization: `Bearer ${process.env.LITELLM_API_KEY ?? ""}` },
					signal: context.signal,
				});
				if (!response.ok) {
					throw new Error(`litellm: GET /models a échoué (${response.status})`);
				}
				const body = (await response.json()) as { data?: LiteLLMModelEntry[] };
				const models = (body.data ?? []).map(({ id }) => modelDefinition(id));
				if (models.length === 0) return stored?.length ? stored : undefined;

				// Conserve le catalogue pour les prochains démarrages hors ligne.
				await context.publish({ persist: { models, checkedAt: Date.now() } });
				return models;
			} catch (error) {
				if (context.signal.aborted) return undefined;
				// Erreur réseau transitoire : ne pas effacer les modèles déjà connus.
				return stored?.length ? stored : undefined;
			}
		},
	});

	// Déploiement Azure AI Foundry supplémentaire, absent du catalogue "azure"
	// figé dans Pi. Le nom du déploiement doit correspondre exactement à cet
	// id (résolu via AZURE_OPENAI_DEPLOYMENT_NAME_MAP sinon l'id lui-même).
	// Les champs techniques (reasoning, compat, thinkingLevelMap) reprennent
	// ceux du deepseek-v4-pro natif : même famille de modèle, mêmes quirks
	// côté API chat-completions ; à corriger si le "-1017" diffère vraiment.
	//
	// Le provider n'est enregistré que si les deux variables sont présentes :
	// sans baseUrl valide, Pi rejette le provider et l'extension entière.
	if (process.env.AZURE_OPENAI_BASE_URL && process.env.AZURE_OPENAI_API_KEY) {
		pi.registerProvider("azure-deepseek", {
			name: "Azure (DeepSeek, extra)",
			// Contrairement à apiKey, baseUrl ne supporte pas l'interpolation
			// "$ENV_VAR" : on lit la variable nous-mêmes, puis on la normalise
			// comme le fait le provider natif "azure" (voir normalizeAzureBaseUrl).
			baseUrl: normalizeAzureBaseUrl(process.env.AZURE_OPENAI_BASE_URL),
			apiKey: "$AZURE_OPENAI_API_KEY",
			api: "openai-completions",
			models: [
				{
					id: "deepseek-v4.1-flash-1017",
					name: "DeepSeek V4.1 Flash (1017)",
					reasoning: true,
					input: ["text"],
					cost: { input: 1.925, output: 3.828, cacheRead: 0.165, cacheWrite: 0 },
					contextWindow: 1000000,
					maxTokens: 384000,
					compat: {
						// Contrairement au déploiement natif "deepseek-v4-pro" (même
						// supportsStrictMode:true dans le catalogue intégré à pi), ce
						// déploiement "-1017" refuse qu'une requête mélange des tools
						// strict:true et strict:false. Or pi ne marque en strict que
						// read/write/edit/bash (via leur constrainedSampling) et laisse
						// tout le reste (grep/find/ls, extensions) en strict:false, donc
						// toute requête avec le jeu d'outils par défaut déclenche
						// "Cannot use strict tool with non-strict tool in the same
						// request". Désactiver le mode strict ici évite le mélange.
						supportsStrictMode: false,
						requiresReasoningContentOnAssistantMessages: true,
						thinkingFormat: "openai",
						supportsMidConvoSystemMessages: true,
						supportsLongCacheRetention: false,
					},
					thinkingLevelMap: {
						minimal: null,
						low: "low",
						medium: "medium",
						high: "high",
						xhigh: null,
						max: null,
					},
				},
			],
		});
	}
}
