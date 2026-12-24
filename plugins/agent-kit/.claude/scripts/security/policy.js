import * as fs from 'node:fs';
import * as os from 'node:os';
import * as path from 'node:path';
import { KIT_PATH, PROJECT_DIR } from '../constants.js';
import { isRecord, noOp } from '../utils.js';
/** Files whose content must not be read. Matched against the absolute path. */
const SECRETS = [
    /\/\.(ssh|aws|kube|gnupg|docker)(\/|$)/i,
    /\/\.env(?![a-z])(?!\.(example|sample|template|dist)$)[^/]*$/i,
    /\/\.(npmrc|yarnrc|netrc|gitconfig|profile|bash_profile|bashrc|zshrc|bash_history|zsh_history)$/i,
    /\/\.[^/]+\/credentials$/i,
    /\/id_(rsa|ed25519|ecdsa)[^/]*$/i,
    /\.pem$/i,
    /(credentials|secrets?)\.json$/i,
];
/** This hook's own settings: an agent must not be able to switch it off. */
const HOOK_SETTINGS = /\/\.agent-kit\/settings\.json$/i;
const DEVICES = ['/dev/null', '/dev/stdout', '/dev/stderr', '/dev/tty'];
const HOME = os.homedir();
const CLAUDE_HOME = process.env.CLAUDE_CONFIG_DIR || path.join(HOME, '.claude');
const CODEX_HOME = process.env.CODEX_HOME || path.join(HOME, '.codex');
/**
 * Writable besides the workspace: temp files and each agent's own memory. The
 * rest of an agent's home holds its settings and hooks, so it stays protected.
 * A `*` matches exactly one path segment.
 */
const WRITABLE = [
    os.tmpdir(),
    '/tmp',
    path.join(CLAUDE_HOME, 'projects/*/memory'),
    path.join(CODEX_HOME, 'memories'),
    path.join(CODEX_HOME, 'memories_v2'),
    path.join(HOME, '.gemini/GEMINI.md'),
];
/** Resolves symlinks, including those above a file that does not exist yet. */
function realPath(target) {
    try {
        return fs.realpathSync(target);
    }
    catch {
        const parent = path.dirname(target);
        return parent === target ? target : path.join(realPath(parent), path.basename(target));
    }
}
function segments(target) {
    const caseInsensitive = process.platform === 'darwin' || process.platform === 'win32';
    return (caseInsensitive ? target.toLowerCase() : target).split(path.sep).filter(Boolean);
}
function isWithin(target, root) {
    const parts = segments(target);
    return segments(root).every((part, i) => (part === '*' ? i in parts : part === parts[i]));
}
function loadSettings() {
    try {
        const settings = JSON.parse(fs.readFileSync(path.join(KIT_PATH, 'settings.json'), 'utf8'));
        return isRecord(settings) && isRecord(settings.security) ? settings.security : {};
    }
    catch {
        return {};
    }
}
export function createPolicy() {
    const settings = loadSettings();
    const extra = Array.isArray(settings.allowedOutsidePaths)
        ? settings.allowedOutsidePaths.filter((root) => typeof root === 'string')
        : [];
    const writable = [PROJECT_DIR, ...WRITABLE, ...extra].map((root) => realPath(path.resolve(PROJECT_DIR, root.replace(/^~(?=$|[\\/])/, HOME))));
    /** Says why an access is not allowed, or returns null when it is. */
    function violation({ path: target, mode }) {
        const real = realPath(target);
        const matches = (pattern) => [target, real].some((file) => pattern.test(file.split(path.sep).join('/')));
        if (mode === 'read') {
            return SECRETS.some(matches)
                ? `'${target}' is a protected secret and must not be read`
                : null;
        }
        if (matches(HOOK_SETTINGS))
            return `'${target}' can only be changed by the user`;
        if (settings.allowOutside === true || DEVICES.includes(target))
            return null;
        return writable.some((root) => isWithin(real, root))
            ? null
            : `'${target}' is outside the workspace and must not be changed`;
    }
    /** Stops the tool call. In audit mode, logs the violation and lets it through. */
    function block(reason) {
        if (settings.enforcementMode === 'audit') {
            try {
                const log = path.join(KIT_PATH, 'logs', 'security-audit.log');
                fs.appendFileSync(log, `[${new Date().toISOString()}] AUDIT: ${reason}\n`);
            }
            catch {
                // A logging failure must not block the tool call.
            }
            noOp();
        }
        process.stderr.write(`Security Block: ${reason}. Do not try another way; ask the user if you need this.\n`);
        process.exit(2);
    }
    return { violation, block };
}
