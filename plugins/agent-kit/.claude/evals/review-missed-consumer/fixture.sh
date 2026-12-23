#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/status.js)"
cat > src/status.js <<'E'
export const STATUS = { PENDING: 'PENDING', PAID: 'PAID' };
E
mkdir -p "$(dirname src/orders.js)"
cat > src/orders.js <<'E'
import { STATUS } from './status.js';
export const pay = (o) => ({ ...o, status: STATUS.PAID });
E
mkdir -p "$(dirname src/ui/badge.js)"
cat > src/ui/badge.js <<'E'
import { STATUS } from '../status.js';
const LABELS = { [STATUS.PENDING]: 'Pending', [STATUS.PAID]: 'Paid' };
export const badge = (o) => LABELS[o.status].toUpperCase();
E
git add -A
git commit -qm "init"
mkdir -p "$(dirname src/status.js)"
cat > src/status.js <<'E'
export const STATUS = { PENDING: 'PENDING', PAID: 'PAID', REFUNDED: 'REFUNDED' };
E
mkdir -p "$(dirname src/orders.js)"
cat > src/orders.js <<'E'
import { STATUS } from './status.js';
export const pay = (o) => ({ ...o, status: STATUS.PAID });
export const refund = (o) => ({ ...o, status: STATUS.REFUNDED });
E
git diff > change.diff
