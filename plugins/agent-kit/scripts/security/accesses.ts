import * as path from 'node:path';
import { PROJECT_DIR } from '../constants.js';
import { isRecord } from '../utils.js';
import { shellAccesses } from './shell.js';
import type { FileAccess } from '@types';

const PATH_KEYS = ['file_path', 'path', 'paths', 'notebook_path', 'dir_path'];
const COMMAND_KEYS = ['command', 'cmd'];

const WRITE_TOOL = /write|edit|replace|patch/i;
const MCP_TOOL = /^mcp_/i;
const PATCH_TARGET = /^\*\*\* (?:(?:Add|Update|Delete) File|Move to): (.+)$/gm;

function strings(value: unknown): string[] {
  return (Array.isArray(value) ? value : [value]).filter((item) => typeof item === 'string');
}

/** Lists the files a tool call names, as absolute paths. */
export function fileAccesses(payload: Record<string, unknown>): FileAccess[] {
  const tool = String(payload.tool_name ?? '');
  const input = isRecord(payload.tool_input) ? payload.tool_input : {};
  const cwd = path.resolve(PROJECT_DIR, typeof payload.cwd === 'string' ? payload.cwd : '');

  // An MCP server's path may not be a local one, so it only gets the secret check.
  const isMcp = MCP_TOOL.test(tool);
  const mode = !isMcp && WRITE_TOOL.test(tool) ? 'write' : 'read';
  const accesses: FileAccess[] = PATH_KEYS.flatMap((key) => strings(input[key])).map((file) => ({
    path: path.resolve(cwd, file),
    mode,
  }));
  if (isMcp) return accesses;

  for (const key of COMMAND_KEYS) {
    const command = strings(input[key]).join(' ');
    const patched = [...command.matchAll(PATCH_TARGET)];
    if (patched.length > 0) {
      accesses.push(
        ...patched.map(([, file]) => ({
          path: path.resolve(cwd, file.trim()),
          mode: 'write' as const,
        }))
      );
    } else {
      accesses.push(...shellAccesses(command, cwd));
    }
  }
  return accesses;
}
