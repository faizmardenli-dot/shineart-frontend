# Deferred Items — Quick Task 260812-n1v

Logged during execution (2026-08-13). Out-of-scope discoveries per the executor scope boundary — NOT fixed.

## 1. `flutter test` fails — stale default counter smoke test

- **File:** `test/widget_test.dart` (Counter increments smoke test)
- **Failure:** `ProviderNotFoundException: Could not find the correct Provider<SplashProvider> above this MyApp Widget` — the scaffold test pumps `MyApp(isWeb: false)` bare and expects counter text `"0"`/`"1"`.
- **Proven pre-existing and unrelated to this task:**
  - Base commit `d96c141`'s `lib/main.dart` is already provider-based (`MultiProvider` + `SplashProvider`) → the test fails on the base too.
  - Task commits (`ff98729`, `194b18d`) touch only `lib/utill/app_constants.dart` and `lib/features/order/providers/order_provider.dart` — not `main.dart`, not `test/`.
  - Failure occurs at app bootstrap, before any order/acted-state logic runs.
- **Suggested fix (for user/orchestrator):** rewrite the smoke test to pump the app inside its provider tree (`MultiProvider` from `main.dart`/`di_container.dart`) or delete the stale scaffold test; optionally add a real provider unit test for `OrderProvider` acted-state (none exist today).

## 2. Pre-existing uncommitted feature baseline in working tree

- ~45 modified files + untracked assets/.planning docs exist in the working tree on top of `d96c141` (the entire sub-account approval workflow feature, including `main.dart` provider wiring and the acted-state code that this task builds on).
- `git log --all -S "actedOnOrderIds" -- lib/` proves the acted-state code exists in NO commit — research's canonical refs (e31c97c, 3bd4960) do not contain it.
- **Not committed by this task** (except the unavoidable baseline content inside the two task files' blobs). The user/orchestrator should decide when/how to commit the remaining feature work.
