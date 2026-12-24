import * as os from 'os';
import * as path from 'path';

export const AGENT_KIT_HOME = path.join(os.homedir(), '.agent-kit');
export const CREDENTIALS_FILE = path.join(AGENT_KIT_HOME, 'credentials');
