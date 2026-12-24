#!/usr/bin/env node
/**
 * Agent-Kit MCP Server
 * Provides custom tools for agent orchestration
 *
 * Modular architecture - tools split into separate modules
 */

import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';

import { registerCoreTools } from '../mcp/core.js';
import { registerAgentTools } from '../mcp/agent.js';
import { registerIntegrationTools } from '../mcp/integration.js';

const server = new McpServer({
  name: 'kit-agents',
  version: '1.0.0',
});

// ═══════════════════════════════════════════════════════════════
// REGISTER MODULAR TOOLS
// ═══════════════════════════════════════════════════════════════

registerIntegrationTools(server);
registerCoreTools(server);
registerAgentTools(server);

// ═══════════════════════════════════════════════════════════════
// START SERVER
// ═══════════════════════════════════════════════════════════════

const transport = new StdioServerTransport();
await server.connect(transport);
