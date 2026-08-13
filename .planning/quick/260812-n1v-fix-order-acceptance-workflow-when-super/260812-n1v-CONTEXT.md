# Quick Task 260812-n1v: Fix order acceptance workflow deadlock - Context

**Gathered:** 2026-08-12
**Status:** Ready for planning

<domain>
## Task Boundary

Fix order acceptance workflow bugs (supervisor → manager):

1. When the supervisor edits an order, the manager cannot edit/act on it afterwards (no buttons appear).
2. When the manager edits quantities and saves, the order page shows no accept/reject/edit buttons afterwards.

</domain>

<decisions>
## Implementation Decisions

### Edit behavior
- After an edit, the acting user keeps ALL buttons visible (Approve / Reject / Edit).
- An edit does NOT consume the approver's turn — it is not a terminal action.
- `_markOrderActed` must be REMOVED from the edit path (`updateOrderQuantities`); it stays on approve/reject only.

### Account model
- Supervisor and manager are SEPARATE accounts (separate logins).
- The acted-order state is stored per user (SharedPreferences key `acted_on_order_ids_<userId>`) — keep per-user storage.

### Backend status transition
- After an edit, the backend KEEPS the order in the same tier status
  (supervisor edit → still `waiting_for_supervisor_approval`;
  manager edit → still `waiting_for_manager_approval`).
- Therefore the editor must still be able to approve/reject — the deadlock is caused by the edit marking the order as acted.

### Manager-after-edit expectation
- The manager only gets action buttons after the supervisor APPROVES (tier advances).
- This is enforced by the backend tier-aware pending list + per-tier notifications; the client cannot detect the viewer's role (no role field in UserInfoModel) — do not attempt role detection client-side.

### Legacy data self-heal
- Existing installs may already have orders marked as acted by the buggy edit path
  (deadlocked: buttons hidden, user cannot reach edit/approve).
- Bump the storage key to a v2 key; on first access, DISCARD legacy v1 marks (do not migrate them).
- Cost: supervisors who approved before the update may see buttons again on manager-tier orders
  (transient; backend guards invalid transitions).

### the agent's Discretion
- Exact naming of the new v2 storage constant and unmark helper.
- Whether to also clear the order id from the acted set on successful edit (recommended: yes — self-heal).
- Keep `_markOrderActed` on approve and reject (terminal actions) unchanged.

</decisions>

<specifics>
## Specific Ideas

- Root cause (verified in code): `OrderProvider.updateOrderQuantities()` calls
  `_markOrderActed(orderID)` on success. Both `ButtonWidget` (order details page)
  and `_ActionButtons` (pending approval card) hide ALL approve/reject/edit buttons
  when `hasUserActedOnOrder(orderId)` is true.
- Bug #1 deadlock: supervisor edits → marked → order stays `waiting_for_supervisor_approval`
  → supervisor's buttons gone → tier never advances → manager never gets their turn.
- Bug #2: manager edits → marked → order stays `waiting_for_manager_approval` → manager's buttons gone.
- Files involved:
  - `lib/features/order/providers/order_provider.dart` (mark/unmark + key storage)
  - `lib/utill/app_constants.dart` (storage key constant)
  - `lib/features/order/widgets/button_widget.dart` (read side — no change expected)
  - `lib/features/order/widgets/pending_approval_order_card_widget.dart` (read side — no change expected)

</specifics>

<canonical_refs>
## Canonical References

- Commit e31c97c "feat: sub-account order approval workflow" (original feature)
- Commit 3bd4960 "fix: hide parent actions when sub-account opens their own order" (current gate logic)
- Backend contract (from code comments): PUT /api/v1/customer/order/update-quantities keeps the tier status; POST approve advances tier; POST reject cancels.

</canonical_refs>
