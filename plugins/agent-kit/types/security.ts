export interface SecuritySettings {
  allowOutside?: boolean;
  allowedOutsidePaths?: string[];
  enforcementMode?: 'block' | 'audit';
}

export interface ProjectSettings {
  hasTests?: boolean;
  runTests?: boolean;
}

export interface AgentKitSettings {
  security?: SecuritySettings;
  project?: ProjectSettings;
}

export interface FileAccess {
  /** Absolute path, symlinks not resolved. */
  path: string;
  mode: 'read' | 'write';
}
