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
mkdir -p "$(dirname .agent-kit/handoffs/receipt/plan/README.md)"
cat > .agent-kit/handoffs/receipt/plan/README.md <<'E'
# Receipt totals

> APPROVED · user-request · S

## Done when
- [ ] AC1: a receipt for 1234 cents shows `$12.34`
E
mkdir -p "$(dirname .agent-kit/handoffs/receipt/plan/PLAN.md)"
cat > .agent-kit/handoffs/receipt/plan/PLAN.md <<'E'
# Plan: Receipt totals

> For the implementer: contracts, reuse, tasks, and checks.

## Reuse Map
| Existing asset | Path | Used for |
| :--- | :--- | :--- |
| formatMoney | `src/utils/money.js:2` | the total |

## Tasks
- [ ] [P] **Task 1:** In `src/receipt.js`, show the total with `formatMoney`.
- [ ] [S: 1] **Task 2:** In `test/receipt.test.js`, add one test: `totalCents: 1234` prints `$12.34`.
E
git add -A
git commit -qm "init"
