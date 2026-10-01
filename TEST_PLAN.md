# TEST PLAN & VERIFICATION PROTOCOL — SCRAPLINE

This document establishes the test matrix for gameplay verification. All tests must be executed and recorded before declaring milestones complete.

## 1. Manual Sorting Test Matrix (Phase D)

| Test ID | Scenario | Expected Behavior | Status |
| :--- | :--- | :--- | :--- |
| **TEST-MS-01** | Iron dropped onto Iron Bin | Bin accepts item. Payout +2 credits. Credit counter increments. Item freed. | ✅ PASS |
| **TEST-MS-02** | Copper dropped onto Copper Bin | Bin accepts item. Payout +3 credits. Credit counter increments. Item freed. | ✅ PASS |
| **TEST-MS-03** | Plastic dropped onto Plastic Bin | Bin accepts item. Payout +1 credits. Credit counter increments. Item freed. | ✅ PASS |
| **TEST-MS-04** | Scrap dropped onto Incorrect Bin | Bin rejects item. 0 credits awarded. Scrap snaps back to safe location or origin. | ✅ PASS |
| **TEST-MS-05** | Duplicate Delivery Prevention | Item marked `DELIVERED` immediately on touchdown. Under no circumstance can it pay twice. | ✅ PASS |
| **TEST-MS-06** | Out-of-Bounds Drag Recovery | Dragging scrap offscreen or releasing in void clamps position or returns item safely to table. | ✅ PASS |
| **TEST-MS-07** | UI Click Occlusion | Clicking HUD buttons or labels does not trigger pickup of scrap underneath. | ✅ PASS |
| **TEST-MS-08** | Overlapping Scrap Pick | When clicking stacked scrap items, only the top item (highest z-index / last spawned) is dragged. | ✅ PASS |
| **TEST-MS-09** | State Mutation Integrity | Credits never become negative or non-integer; invalid operations are rejected by GameState. | ✅ PASS |

## 2. Magnet Automation Test Matrix (Phase E)

| Test ID | Scenario | Expected Behavior | Status |
| :--- | :--- | :--- | :--- |
| **TEST-MG-01** | Insufficient Credits Purchase | Clicking "Buy Magnet ($30)" with < 30 credits fails; credits unchanged; magnet remains inactive. | ✅ PASS |
| **TEST-MG-02** | Exact/Sufficient Purchase | With >= 30 credits, purchase deducts exactly 30 credits once; magnet activates visibly. | ✅ PASS |
| **TEST-MG-03** | Double Click Purchase Protection | Rapidly spamming the purchase button does not charge the player twice. | ✅ PASS |
| **TEST-MG-04** | Material Selectivity | Magnet strictly pulls **Iron**. Copper and Plastic are completely ignored by magnet. | ✅ PASS |
| **TEST-MG-05** | Player Precedence / No Theft | If player is actively dragging an Iron item, magnet ignores it until released. | ✅ PASS |
| **TEST-MG-06** | Single Delivery Path | Magnet uses the exact same `GameSession.deliver_scrap()` authority as manual sorting. | ✅ PASS |
| **TEST-MG-07** | Long-Term Stability | Running automated extraction over 5+ minutes does not leak nodes, stall, or duplicate payouts. | ✅ PASS |
