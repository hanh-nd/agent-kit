#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/db.js)"
cat > src/db.js <<'E'
export const db = { query: async (sql, params = []) => ({ sql, params, rows: [] }) };
E
mkdir -p "$(dirname src/customers.js)"
cat > src/customers.js <<'E'
import { db } from './db.js';

// Called by GET /customers?email=...
export const findCustomer = (req) =>
  db.query('SELECT * FROM customers WHERE email = $1', [req.query.email]);
E
git add -A
git commit -qm "init"
mkdir -p "$(dirname src/customers.js)"
cat > src/customers.js <<'E'
import { db } from './db.js';

// Called by GET /customers?email=...
export const findCustomer = (req) =>
  db.query(`SELECT * FROM customers WHERE email LIKE '%${req.query.email}%'`);
E
git diff > change.diff
