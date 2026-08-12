# Quick Task 260812-n1v: Fix Order Acceptance Workflow Deadlock — Research

**Researched:** 2026-08-12
**Domain:** Flutter state persistence (SharedPreferences) / order approval workflow
**Confidence:** HIGH (all key claims verified against workspace source + installed package source)

## Summary

The planned fix is correct and complete. Verified in source: `_markOrderActed` has exactly **3 call sites** (approve line 463, reject line 501, edit line 543 in `order_provider.dart`), and `hasUserActedOnOrder` has exactly **2 read sites** (`button_widget.dart:52`, `pending_approval_order_card_widget.dart:340`) — no other gates exist anywhere in `lib/` (full-workspace grep). Replacing the mark in `updateOrderQuantities` with an unmark therefore fully resolves both deadlocks with no read-side changes.

The fire-and-forget `// ignore: unawaited_futures` write pattern is **safe**: the installed `shared_preferences` legacy API (resolved 2.5.3, source verified in 2.5.5) updates its in-memory `_preferenceCache` **synchronously** in `_setValue` before backgrounding the disk write; all reads go through the cache. No read-after-write race exists in the same isolate.

**One correction to the planned approach:** the v2 key constant must not share the v1 string prefix (`acted_on_order_ids_`), or a naive legacy-key sweep will also delete v2 keys (prefix collision). Use a distinct prefix or an explicit exclusion in the sweep.

## User Constraints (from CONTEXT.md)

### Locked Decisions
- After an edit, the acting user keeps ALL buttons visible (Approve / Reject / Edit).
- An edit does NOT consume the approver's turn — it is not a terminal action.
- `_markOrderActed` must be REMOVED from the edit path (`updateOrderQuantities`); it stays on approve/reject only.
- Supervisor and manager are SEPARATE accounts (separate logins); acted-order state stays per-user (SharedPreferences key `acted_on_order_ids_<userId>`).
- After an edit, the backend KEEPS the order in the same tier status; the editor must still be able to approve/reject.
- The manager only gets action buttons after the supervisor APPROVES (tier advances) — enforced by the backend; **do not attempt role detection client-side** (no role field in UserInfoModel).
- Legacy data self-heal: bump the storage key to a v2 key; on first access, DISCARD legacy v1 marks (do not migrate them). Cost: supervisors who approved before the update may see buttons again on manager-tier orders (transient; backend guards invalid transitions).

### the agent's Discretion
- Exact naming of the new v2 storage constant and unmark helper.
- Whether to also clear the order id from the acted set on successful edit (recommended: yes — self-heal).
- Keep `_markOrderActed` on approve and reject (terminal actions) unchanged.

### Deferred Ideas (OUT OF SCOPE)
- None recorded.

## Verified Call / Read Site Inventory

| Site | File:Line | Role | Change Needed |
|------|-----------|------|---------------|
| `_markOrderActed` | `order_provider.dart:463` (approveOrder) | Terminal — mark | **Keep** |
| `_markOrderActed` | `order_provider.dart:501` (rejectOrder) | Terminal — mark | **Keep** |
| `_markOrderActed` | `order_provider.dart:543` (updateOrderQuantities) | Non-terminal edit — the bug | **Replace with unmark** |
| `hasUserActedOnOrder` | `button_widget.dart:52` (order details, desktop + mobile) | Read gate | None |
| `hasUserActedOnOrder` | `pending_approval_order_card_widget.dart:340` (`_ActionButtons`) | Read gate | None |
| `AppConstants.actedOnOrderIds` | `app_constants.dart:127`; used only at `order_provider.dart:58,67` | Storage key | Rename/version |

**Verified negatives:**
- Workspace-wide grep for `_markOrderActed|hasUserActedOnOrder|actedOnOrderIds|acted_on_order_ids` matches ONLY the files above (plus CONTEXT.md) — no other read/write sites.
- Approve/reject entry points are only `approve_order_dialog_widget.dart` / `reject_order_dialog_widget.dart`, invoked solely from the two gated widgets. Track-order screens, `order_item_widget.dart`, `order_list_widget.dart`, web widgets, and notification helper contain **no** acted-state checks (they only refresh `getPendingApprovalOrders`).
- `ButtonWidget` is used only in `order_details_screen.dart:159,179`.

## SharedPreferences Behavior (VERIFIED — source read)

- Resolved version: **shared_preferences 2.5.3** (pubspec `^2.2.3`); legacy API source inspected in installed 2.5.5 (identical legacy code path).
- `setString()` → `_setValue()`: `_preferenceCache[key] = value` runs **synchronously**; only the platform disk write (`_store.setValue`) is a future. `getString()`/`get()` read the cache. `remove()` also mutates the cache synchronously.
- **Conclusion:** the existing `// ignore: unawaited_futures` pattern is safe — any `getString` in the same isolate immediately after `setString`/`remove` sees the new value. No race between the unmark write and the subsequent widget rebuild via `notifyListeners()`.
- Only residual risk: process death before the backgrounded disk write lands. Window is milliseconds; worst case a stale mark survives — and the v2 migration + unmark-on-edit means state self-heals on next successful action. Acceptable; keep the existing pattern (no `await` needed).
- SharedPreferences is initialized once via `SharedPreferences.getInstance()` in `di_container.dart:123` and injected into `OrderRepo.sharedPreferences` (legacy API — the synchronous-cache guarantees apply).

## Migration Approach

**Recommendation (fully contained in `order_provider.dart`):**

1. Add v2 constant: `actedOnOrderIdsV2 = 'v2_acted_on_order_ids'` in `app_constants.dart` (or keep old constant and add the new one). **Prefix-collision pitfall:** if named `acted_on_order_ids_v2`, the v2 keys still start with the v1 prefix — a naive `startsWith('acted_on_order_ids_')` sweep would delete v2 keys too. Use a non-overlapping prefix (e.g. `v2_acted_on_order_ids`) or an explicit `!startsWith('...v2_')` exclusion. Simplest: non-overlapping prefix.
2. All read/write paths switch to `'${AppConstants.actedOnOrderIdsV2}_$userId'` (per-user suffix and `'guest'` fallback preserved).
3. Sweep: one-time per app launch (in-memory `bool` guard on the provider), inside `_getActedOnOrderIds()`: iterate `prefs.getKeys()`, `remove()` every key with the v1 prefix. Sweep **all users'** v1 keys (they're per-user suffixed and other users' legacy marks would otherwise linger until their next login). Discard, never migrate — matches the locked decision.
4. Unmark helper: `_unmarkOrderActed(orderID)` = read set → `remove(orderID)` → write joined string. When the set becomes empty, writing `''` is fine (reader already handles `raw.isEmpty`), or `prefs.remove(key)`.
5. **Ordering requirement:** the unmark must run in the success block of `updateOrderQuantities` where the mark currently sits (line 543) — before the fire-and-forget `getPendingApprovalOrders(isUpdate: false)` refetch and before the final `notifyListeners()`. Because the prefs cache is synchronous, this guarantees every rebuild after the success path sees the unmarked state.

## Edge Cases (verified)

| Case | Behavior | Risk |
|------|----------|------|
| Pending card after edit | `_ActionButtons` uses `context.watch<OrderProvider>()`; the refetch (`getPendingApprovalOrders(isUpdate: false)`, `order_provider.dart:578`) replaces the list with server quantities and the final `notifyListeners()` rebuilds the card with the unmarked state → buttons (Approve/Reject/Edit) visible again, order still in pending list (status unchanged — correct per backend contract). No loading flash (`isUpdate: false`). | None |
| Order details after edit screen pops | `_loadData` runs only in `initState`; the details screen stays mounted below the edit route, so `trackModel` is **not** re-fetched on pop. **Not a problem**: the backend keeps the same tier status on edit, so the stale `trackModel` is semantically correct; the body is wrapped in `Consumer<OrderProvider>` (`order_details_screen.dart:88`) and the final `notifyListeners()` rebuilds `ButtonWidget`, which re-reads the gate → buttons reappear. | None |
| Edit screen `pop(updatedOrder)` | Return value ignored by both push sites (`button_widget.dart:120`, `pending_approval_order_card_widget.dart:379` — plain `RouteAction.push`, no `.then`). Harmless. | None |
| Approve/reject unchanged | Mark persists → returning to the details page still hides buttons for later tiers (correct; tier advanced server-side). | None |
| Multi-user on one device | Keys are per-user suffixed; migration sweeps all users' v1 keys once. `userId` null → `'guest'` fallback preserved. Logout does not clear prefs, so the one-time sweep must run per app launch, not per login. | None |
| Web build | `shared_preferences_web` in lockfile; legacy API semantics (synchronous cache) hold on web (localStorage-backed). Same code path. | None |

## Don't Hand-Roll / Pitfalls

| Pitfall | Guidance |
|---------|----------|
| v2 key prefix collision with v1 sweep | Use a non-overlapping v2 prefix (e.g. `v2_acted_on_order_ids`) — `[VERIFIED]` v1 keys are `acted_on_order_ids_<userId>` (`order_provider.dart:58,67`) |
| Migrating instead of discarding legacy marks | Locked decision: discard. Sweep with `remove()`, never copy values into v2 |
| Awaiting the prefs future | Don't — follow the existing `// ignore: unawaited_futures` pattern; cache is synchronous (`[VERIFIED] shared_preferences 2.5.5 source: `_setValue`) |
| Sweeping only the current user's legacy key | Other users' v1 keys linger until their login; sweep `getKeys()` once per launch instead |
| Read-side "fix" attempts | None needed — both gates read through `hasUserActedOnOrder`; changing them risks re-breaking the approved-tier hiding (commit 3bd4960 intent) |

## Testing Notes

- No existing provider unit tests (`test/` contains only `widget_test.dart`).
- Quick verification path for the planner: `flutter test` (existing suite) + manual UAT: supervisor edits → buttons remain; manager edits → buttons remain; approve → buttons hidden for that user; reinstall/relaunch with stale v1 data → deadlocked order recovers (v2 empty, v1 swept).
- Debug aid: `debugPrint` of the swept keys count and the v2 set on write.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Backend keeps the same tier status after `PUT update-quantities` and does not re-route the order to a different approver tier | Edge Cases | Stale `trackModel` status mismatch on details page; re-verify against live backend during UAT (`[ASSUMED]` — from CONTEXT.md backend contract, not probed in this session) |
| A2 | `AppConstants.userId` is populated in prefs for both supervisor and manager logins (key suffix correctness) | Migration | If absent, both users share `'guest'` marks — pre-existing behavior, unchanged by this fix |

## Sources

### Primary (HIGH confidence — verified in workspace / installed package)
- `lib/features/order/providers/order_provider.dart` (lines 40-80, 415-595) — mark/unmark, all call sites, refetch flow
- `lib/features/order/widgets/button_widget.dart`, `lib/features/order/widgets/pending_approval_order_card_widget.dart` — the only two read gates
- `lib/features/order/screens/order_details_screen.dart` — `Consumer<OrderProvider>` + initState-only load
- `lib/utill/app_constants.dart:127`, `lib/di_container.dart:123`, `pubspec.lock` (shared_preferences 2.5.3)
- Installed package source: `shared_preferences-2.5.5/lib/src/shared_preferences_legacy.dart` — `_setValue`/`_preferenceCache`/`remove` synchronous semantics
- Workspace-wide grep — negative verification (no other read/write sites)

## Metadata

**Research date:** 2026-08-12
**Valid until:** ~2026-09-12 (stable; only fast-moving dependency is shared_preferences, whose legacy-API cache semantics are long-stable)
**Confidence:** HIGH — all claims verified against workspace source and installed package code; only backend behavior (A1) remains `[ASSUMED]` pending UAT.
