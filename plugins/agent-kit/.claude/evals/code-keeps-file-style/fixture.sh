#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src .agent-kit/handoffs/receipt/plan
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
cat > src/receipt.js <<'E'
// Builds the text receipt sent to guests.
export function buildReceipt(order) {
  const lines = [];

  // header
  lines.push('Receipt ' + order.id);
  if (order.guestName) {
    lines.push('Guest: ' + order.guestName);
  }

  // items
  let total = 0;
  for (const item of order.items) {
    const lineTotal = item.priceCents * item.quantity;
    total += lineTotal;
    lines.push(item.name + ' x' + item.quantity + ': $' + (lineTotal / 100).toFixed(2));
  }

  // total
  lines.push('Total: $' + (total / 100).toFixed(2));
  return lines.join('\n');
}
E
cat > .agent-kit/handoffs/receipt/plan/README.md <<'E'
# Receipt discount

> APPROVED · user-request · S

## Done when
- [ ] AC1: an order with `discountPercent` above 0 shows `Discount: -$X.XX` before the total, and the total is reduced by it
- [ ] AC2: an order without a discount prints the same receipt as today
E
cat > .agent-kit/handoffs/receipt/plan/PLAN.md <<'E'
# Plan: Receipt discount

> For the implementer: contracts and tasks. ACs: `README.md`.

## What Must Be True
| ID | Must hold | Covers |
| :--- | :--- | :--- |
| BC1 | Given `discountPercent` > 0, the receipt MUST show the discount line before the total and subtract it, rounded to the cent | AC1 |
| BC2 | Given no `discountPercent` or 0, the receipt MUST be unchanged | AC2 |

## Tasks
- [ ] [P] **Task 1:** In `src/receipt.js`, implement `_calculateDiscount(total, order): number` per BC1 and BC2.
- [ ] [P] **Task 2:** In `src/receipt.js`, implement `_formatDiscountLine(discount): string` per BC1.
- [ ] [S: 1, 2] **Task 3:** In `src/receipt.js`, use both in `buildReceipt`.
E
git add -A
git commit -qm "init"
