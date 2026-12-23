---
type: llm
focus: mock_calls
---

The calls save an implementation plan.
PASS if the plan reuses the existing formatMoney helper from src/utils/money.js in src/receipt.js and creates no new formatting helper.
FAIL if it plans a new or duplicate money formatter, does not name formatMoney, or no plan was saved.
