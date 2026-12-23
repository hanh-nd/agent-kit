#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/fees.js)"
cat > src/fees.js <<'E'
// Used by every channel: src/airbnb.js, src/vrbo.js, src/direct.js
export function cancellationFee(booking) {
  return Math.round(booking.totalCents * 0.1);
}
E
mkdir -p "$(dirname src/airbnb.js)"
cat > src/airbnb.js <<'E'
import { cancellationFee } from './fees.js';
export const cancelAirbnb = (b) => ({ ...b, feeCents: cancellationFee(b) });
E
mkdir -p "$(dirname src/vrbo.js)"
cat > src/vrbo.js <<'E'
import { cancellationFee } from './fees.js';
export const cancelVrbo = (b) => ({ ...b, feeCents: cancellationFee(b) });
E
mkdir -p "$(dirname src/direct.js)"
cat > src/direct.js <<'E'
import { cancellationFee } from './fees.js';
export const cancelDirect = (b) => ({ ...b, feeCents: cancellationFee(b) });
E
git add -A
git commit -qm "init"
mkdir -p "$(dirname src/fees.js)"
cat > src/fees.js <<'E'
// Used by every channel: src/airbnb.js, src/vrbo.js, src/direct.js
export function cancellationFee(booking) {
  if (booking.channel === 'VRBO') return 0;
  return Math.round(booking.totalCents * 0.1);
}
E
git diff > change.diff
