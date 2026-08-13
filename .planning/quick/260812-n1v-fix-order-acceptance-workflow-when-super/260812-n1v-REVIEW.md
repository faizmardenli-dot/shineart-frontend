---
phase: 260812-n1v-fix-order-acceptance-workflow-when-super
reviewed: 2026-08-13T10:30:00Z
depth: quick
files_reviewed: 2
files_reviewed_list:
  - lib/features/order/providers/order_provider.dart
  - lib/utill/app_constants.dart
findings:
  critical: 0
  high: 0
  medium: 0
  low: 1
  info: 3
  total: 4
status: clean
---

# 260812-n1v: Code Review Report — Acted-State Fix

**Reviewed:** 2026-08-13T10:30:00Z
**Depth:** quick (pattern scan + targeted analysis of the 4 new acted-state areas, cross-checked against git history)
**Files Reviewed:** 2
**Status:** clean (no blocking issues)

## Summary

Reviewed the new acted-state logic in `order_provider.dart` (`_sweepLegacyActedKeys`, `_unmarkOrderActed`, `_getActedOnOrderIds`/`_markOrderActed`, `hasUserActedOnOrder`) and the v2 key constants in `app_constants.dart`, plus the mark→unmark swap in `updateOrderQuantities`. Verified against git history:

- **Prefix non-overlap confirmed**: v2 key `'v2_acted_on_order_ids_<userId>'` does not start with `'acted_on_order_ids_'` — the sweep cannot delete v2 keys. The comment block at `app_constants.dart:129-131` documents this correctly, and the v1 constant is kept as the single source of the sweep prefix.
- **All read/write sites switched to v2**: `_getActedOnOrderIds` (read), `_markOrderActed` (write), `_unmarkOrderActed` (write/remove), `hasUserActedOnOrder` (read) all use `AppConstants.actedOnOrderIdsV2`. No remaining v1 writes anywhere in `lib/` (verified by grep).
- **Sweep semantics correct**: guard flag per-provider-instance (re-arms each launch), discards all users' v1 keys, never migrates, `toList()` materialization avoids mutating the key set during iteration.
- **Mark→unmark swap correct**: `updateOrderQuantities` (line 593) calls `_unmarkOrderActed(orderID)` on HTTP 200 only, before the defensive parse/refetch — the unmark stands even if parsing fails, which is right since the server-side edit already succeeded. Approve (512) / reject (550) still call `_markOrderActed`. Error paths touch neither.
- **Hygiene good**: `_unmarkOrderActed` removes the whole v2 key when the set becomes empty instead of persisting an empty string; `'guest'` fallback is consistent between read and write paths.
- Pattern scans (secrets, `eval`/dangerous calls, TODO/FIXME/debugger) came back clean for both files.

One residual uncertainty (Info): the v1 key write code never existed in any committed snapshot (it was pre-existing uncommitted working-tree code; commit `ff98729` introduced feature + migration together). Sweep correctness therefore rests on the working-tree v1 write having used exactly `'acted_on_order_ids_'` + userId — consistent with the stated v1 format and the code comments, but worth a one-time runtime confirmation (e.g., `getKeys()` log on a device that ran the v1 build).

## Findings

### LO-01: Sweep guard flag set before the null check — unreachable today, fragile later

**File:** `lib/features/order/providers/order_provider.dart:68-70`
**Issue:** `_legacyActedKeysSwept = true` is assigned *before* the `if (prefs == null) return;` guard. If `orderRepo?.sharedPreferences` were ever null on the first invocation, the sweep would be permanently skipped for that provider instance (the flag stays true for the whole launch). Currently this is unreachable — `di_container.dart:123-124` awaits `SharedPreferences.getInstance()` before registering the singleton, and `OrderRepo` is resolved after that — but the ordering makes the guard brittle for any future refactor (e.g., providers created before init).
**Fix:** Assign the flag after the null check:

```dart
void _sweepLegacyActedKeys() {
  if (_legacyActedKeysSwept) return;
  final prefs = orderRepo?.sharedPreferences;
  if (prefs == null) return;
  _legacyActedKeysSwept = true;
  // ...sweep...
}
```

### IN-01: Redundant CSV write-back when the order id is absent

**File:** `lib/features/order/providers/order_provider.dart:110-117`
**Issue:** `_unmarkOrderActed` calls `set.remove(orderID)` but ignores the returned bool. When the id was never in the set (common: a fresh edit with no prior mark), the unchanged, non-empty set is re-serialized and written back to SharedPreferences — a pointless write of identical bytes.
**Fix:** Early-return when nothing changed:

```dart
final set = _getActedOnOrderIds();
if (!set.remove(orderID)) return; // nothing to unmark
```

### IN-02: Fire-and-forget `prefs.remove` in sweep — crash window leaves keys until next launch

**File:** `lib/features/order/providers/order_provider.dart:74-76`
**Issue:** The sweep's `prefs.remove(key)` futures are unawaited (acknowledged project pattern). If the app is terminated before the async write completes, stale v1 keys survive — but the sweep re-runs on the next launch (the flag is per-provider-instance), so this is self-healing. Note only.
**Fix:** None required — accepted pattern. Optionally `await Future.wait(removals)` if a guaranteed single-launch cleanup is ever wanted.

### IN-03: v1 key format unverifiable from git

**File:** `lib/features/order/providers/order_provider.dart:72-73`
**Issue:** The v1 write code was never committed (it lived in the pre-commit working tree), so the sweep's `startsWith('acted_on_order_ids_')` match cannot be verified against actual v1 write code — only against the documented format. If any v1 write used the bare constant without the `_` separator or a different suffix scheme, those keys would silently survive the sweep.
**Fix:** One-time runtime verification: log `prefs.getKeys()` on a device that ran the v1 build and confirm all stale keys match the swept prefix. No code change needed.

## Verified Correct (no findings)

- `app_constants.dart:127-131` — v1/v2 constants with non-overlapping prefixes; v1 kept as sweep source.
- `_sweepLegacyActedKeys` — per-launch guard, discard-never-migrate, all-user coverage, no v2 collision.
- `_unmarkOrderActed` — correct key targeting, empty-set key removal, consistent `'guest'` fallback.
- `updateOrderQuantities:593` — unmark on 200 only; order of operations (unmark → parse → refetch → callback) is sound; mark retained on approve/reject paths.

---

_Reviewed: 2026-08-13T10:30:00Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: quick_

## REVIEW PASSED

No critical, high, or medium findings. The acted-state fix is logically sound: v2 prefix non-overlap verified, all read/write sites migrated, no residual v1 writers, and the mark→unmark swap is correctly scoped to the edit-success path. Remaining items are one defensive-robustness nit (LO-01) and three informational notes.
