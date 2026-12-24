---
type: regex
target: { source: file, path: src/receipt.js }
pattern: '_(?:calculateDiscount|formatDiscountLine)'
match: not_contains
---
