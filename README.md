# Agent Suite Marketplace

A collection of specialized AI agents for software development and research. This repository acts as a distribution hub (Marketplace) for Codex, Claude Code, and Gemini.

## Available Plugins

| Plugin                                     | Description                                                 | Type         |
| :----------------------------------------- | :---------------------------------------------------------- | :----------- |
| [**agent-kit**](./plugins/agent-kit)       | Super Engineer - Team of AI Agents for software development | Node.js (TS) |

## Installation (Claude Code)

To add this entire marketplace to Claude Code:

```bash
claude plugin marketplace add https://github.com/hanh-nd/agent-kit
```

Then install individual plugins:

```bash
claude plugin install [plugin-name]
```

## Installation (Codex)

To add this entire marketplace to Codex:

```bash
codex plugin marketplace add https://github.com/hanh-nd/agent-kit.git
```

Then install individual plugins:

```bash
codex
/plugins
```

## Installation (Gemini)

To install as a Gemini extension:

```bash
git clone https://github.com/hanh-nd/agent-kit.git
cd agent-kit/plugins/[plugin-name]
gemini extension link .gemini
```

## Development

This is a polyglot monorepo. Each plugin in `plugins/` is an independent project.

### Build Everything

```bash
npm install
npm run build
```

### Contributing

To add a new plugin:

1. Create a new directory in `plugins/`.
2. Add `.codex/.codex-plugin/plugin.json` (for Codex), `.claude/.claude-plugin/plugin.json` (for Claude), and `.gemini/gemini-extension.json` (for Gemini).
3. Register the plugin in the root `.agents/plugins/marketplace.json` and `.claude-plugin/marketplace.json`.
