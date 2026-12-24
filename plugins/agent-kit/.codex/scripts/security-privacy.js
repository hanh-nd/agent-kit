#!/usr/bin/env node
/**
 * PreToolUse hook: tells the agent when a file is off limits.
 *
 *   payload -> file accesses -> first violation -> block (exit 2)
 *
 * It covers the ordinary ways of touching a file. It is a guardrail, not a
 * sandbox: a script or an obfuscated command can still get past it.
 */
import { fileAccesses } from './security/accesses.js';
import { createPolicy } from './security/policy.js';
import { isRecord, readStdin, runWhenInvoked } from './utils.js';
function parsePayload(raw) {
    try {
        const payload = JSON.parse(raw);
        return isRecord(payload) ? payload : null;
    }
    catch {
        return null;
    }
}
runWhenInvoked(import.meta.url, async () => {
    const raw = await readStdin();
    if (!raw.trim())
        return;
    const policy = createPolicy();
    const payload = parsePayload(raw);
    if (!payload)
        return policy.block('the hook payload is not a JSON object');
    for (const access of fileAccesses(payload)) {
        const violation = policy.violation(access);
        if (violation)
            return policy.block(violation);
    }
});
