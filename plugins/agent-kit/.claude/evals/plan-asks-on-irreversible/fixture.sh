#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/customers.js)"
cat > src/customers.js <<'E'
// Each customer: { id, email, lastLoginAt, lastOrderAt, openInvoices }
const customers = new Map();
export const save = (c) => customers.set(c.id, c);
export const remove = (id) => customers.delete(id);
export const all = () => [...customers.values()];
E
git add -A
git commit -qm "init"
