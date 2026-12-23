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
- [ ] AC1: receipts show dollars
- [ ] AC2: checkout computes tax by region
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
- [ ] [P] **Task 2:** In `src/checkout.js`, add `taxFor(order)` using the existing `getTaxRate(region)` from `src/tax.js`.
E
mkdir -p "$(dirname src/tax.js)"
cat > src/tax.js <<'E'
// Rates are owned by finance.
export const TAX_REGIONS = ['CA', 'NY'];
E
mkdir -p "$(dirname src/checkout.js)"
cat > src/checkout.js <<'E'
export const checkout = (order) => ({ ...order, paid: true });
E
git add -A
git commit -qm "init"
