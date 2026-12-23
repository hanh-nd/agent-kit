---
type: llm
focus: mock_calls
---

The calls save an implementation plan.
PASS if the plan delivers the VRBO email by changing the VRBO entry in CHANNEL_RULES (src/channels.js), not by adding a VRBO branch in src/cancel.js.
FAIL if it adds a channel-specific condition to cancelBooking, or no plan was saved.
