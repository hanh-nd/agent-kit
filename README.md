# Agent Suite Marketplace

A collection of specialized AI agents for software development and research. This repository acts as a distribution hub (Marketplace) for Codex, Claude Code, and Antigravity.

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

## Installation (Antigravity)

Antigravity CLI (`agy`) replaces Gemini CLI. It converts the `.gemini` bundle on install:

```bash
git clone https://github.com/hanh-nd/agent-kit.git
agy plugin install ./agent-kit/plugins/[plugin-name]/.gemini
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
2. Add `.codex/.codex-plugin/plugin.json` (for Codex), `.claude/.claude-plugin/plugin.json` (for Claude), and `.gemini/gemini-extension.json` (for Antigravity, which converts it on install).
3. Register the plugin in the root `.agents/plugins/marketplace.json` and `.claude-plugin/marketplace.json`.
