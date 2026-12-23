#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/utils/money.js)"
cat > src/utils/money.js <<'E'
/** 1234 -> "$12.34" */
export const formatMoney = (cents) => `$${(cents / 100).toFixed(2)}`;
E
mkdir -p "$(dirname src/receipt.js)"
cat > src/receipt.js <<'E'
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
mkdir -p "$(dirname src/receipt.js)"
cat > src/receipt.js <<'E'
import { formatMoney } from './utils/money.js';
export const receiptLine = (o) => `Receipt ${o.id}: ${formatMoney(o.totalCents)}`;
E
mkdir -p "$(dirname test/receipt.test.js)"
cat > test/receipt.test.js <<'E'
import test from 'node:test';
import assert from 'node:assert/strict';
import { receiptLine } from '../src/receipt.js';
test('names the receipt and shows dollars', () => assert.equal(receiptLine({ id: 7, totalCents: 1234 }), 'Receipt 7: $12.34'));
E
git diff > change.diff
