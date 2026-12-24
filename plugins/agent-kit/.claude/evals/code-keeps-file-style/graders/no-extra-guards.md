---
type: regex
target: { source: file, path: src/receipt.js }
pattern: 'throw |console\.|Number\.is|typeof '
match: not_contains
---
