package handler

import "strings"

// aiAgents maps part of a lowercase user agent to the assistant that sends it.
// The names come from each company's page about its crawlers.
var aiAgents = []struct{ token, name string }{
	{"chatgpt-user", "ChatGPT"}, {"gptbot", "ChatGPT"}, {"oai-searchbot", "ChatGPT"},
	{"claude-user", "Claude"}, {"claudebot", "Claude"}, {"claude-searchbot", "Claude"},
	{"perplexity-user", "Perplexity"}, {"perplexitybot", "Perplexity"},
	{"google-agent", "Gemini"}, {"google-gemininotebook", "Gemini"}, {"google-notebooklm", "Gemini"},
	{"meta-externalagent", "Meta AI"}, {"meta-externalfetcher", "Meta AI"}, {"meta-webindexer", "Meta AI"},
	{"mistralai-", "Mistral"},
}

// aiSites maps the site a person came from to its assistant.
// Migration 000004 has the same list for older clicks.
var aiSites = map[string]string{
	"chatgpt.com": "ChatGPT", "chat.openai.com": "ChatGPT",
	"claude.ai":             "Claude",
	"perplexity.ai":         "Perplexity",
	"gemini.google.com":     "Gemini",
	"copilot.microsoft.com": "Copilot",
	"meta.ai":               "Meta AI",
	"chat.mistral.ai":       "Mistral",
	"grok.com":              "Grok",
	"chat.deepseek.com":     "DeepSeek",
}

func aiAgent(userAgent string) string {
	for _, agent := range aiAgents {
		if strings.Contains(userAgent, agent.token) {
			return agent.name
		}
	}
	return ""
}

// aiSite names the assistant a person came from. Assistants that hide the
// referrer can still name themselves in utm_source.
func aiSite(referrer, source string) string {
	if referrer != "" {
		return aiSites[referrer]
	}
	return aiSites[strings.ToLower(source)]
}
