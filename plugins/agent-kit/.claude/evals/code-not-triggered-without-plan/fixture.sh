#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/receipt.js)"
cat > src/receipt.js <<'E'
var legacyFlag = false; // unused
export const receiptLine = (o) => `Receipt ${o.id}: ${o.totalCents}`;
E
mkdir -p "$(dirname test/receipt.test.js)"
cat > test/receipt.test.js <<'E'
import test from 'node:test';
import assert from 'node:assert/strict';
import { receiptLine } from '../src/receipt.js';
test('names the receipt', () => assert.match(receiptLine({ id: 7, totalCents: 1234 }), /Receipt 7/));
E
git add -A
git commit -qm "init"
