/**
 * Configuration utilities
 * Shared configuration constants
 */

/**
 * Default file extensions - expanded to support more languages
 * Used by kit_get_project_context and other tools
 */
export const DEFAULT_EXTENSIONS = [
  '.ts',
  '.js',
  '.tsx',
  '.jsx', // JavaScript/TypeScript
  '.py', // Python
  '.go', // Go
  '.rs', // Rust
  '.java',
  '.kt', // Java/Kotlin
  '.cpp',
  '.c',
  '.h',
  '.hpp', // C/C++
  '.php', // PHP
  '.rb', // Ruby
  '.swift', // Swift
  '.vue',
  '.svelte', // Frontend frameworks
  '.json',
  '.yaml',
  '.yml', // Config files
  '.md', // Documentation
];

/**
 * Sensitive files that agents are FORBIDDEN from reading/writing.
 */
export const FORBIDDEN_FILES: string[] = [
  '.env',
  '.bashrc',
  '.zshrc',
  '.profile',
  '.bash_profile',
  '.bash_history',
  '.zsh_history',
  'config.mjs',
  '.npmrc',
  '.yarnrc',
  '.netrc',
  '.gitconfig',
  'credentials', // ~/.agent-kit/credentials file
];

/**
 * Regex patterns (case-insensitive) matched against path.basename.
 */
export const FORBIDDEN_PATTERNS: RegExp[] = [
  /^\.env$/i, // .env, .Env — case-insensitive exact
  /^\.env[^a-z]/i, // .env_bak, .env-prod, .env.local
  /^id_rsa/i, // SSH private keys
  /^id_ed25519/i,
  /^id_ecdsa/i,
  /\.pem$/i, // Certificates
  /credentials\.json$/i,
  /secrets\.json$/i,
  /secret\.json$/i,
];

/**
 * Directory name segments that are always blocked.
 */
export const FORBIDDEN_DIRS: string[] = ['.git', '.ssh', '.aws', '.kube', '.gnupg', '.docker'];
