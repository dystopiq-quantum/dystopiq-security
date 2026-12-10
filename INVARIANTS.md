# Account Security Invariants

This document specifies the state invariants that `DystopiqAccount` must uphold across all reachable call sequences. Each invariant is enforced by stateful Foundry invariant tests in `invariants/DystopiqAccount.invariant.t.sol`.

## 1. Nonce Monotonicity (`invariant_nonceMonotonic`)

- `account.nonce()` must never decrease across any sequence of hybrid executions, classic transfers, session calls, recoveries, or reverted transactions.
- Every successful `executeHybrid` or `executeClassic` increments `account.nonce()` by exactly `1`.

## 2. Settings Only Via Hybrid (`invariant_settingsOnlyViaHybrid`)

- Sensitive configuration state (`owner`, `pqAlgId`, `pqKeyHash`, `dailyLimit`, `guardian`) and session authorizations (`authorizeSession`, `clearAllSessions`) are guarded by `onlySelf` (`msg.sender == address(this)`).
- Neither `executeClassic` nor `executeSession` can target `address(this)`, and direct external calls to settings functions always revert with `OnlySelf`.
- Therefore, `dailyLimit`, `guardian`, and authorized sessions can only change through a valid `executeHybrid` self-call. `owner`, `pqAlgId`, and `pqKeyHash` can only change through `executeHybrid` or `completeRecovery` after `RECOVERY_DELAY`.

## 3. Classic Path Bounded by Daily Limit (`invariant_classicBoundedByDailyLimit`)

- Within any 24-hour window (`block.timestamp < dayStart + 1 days`), cumulative native value transferred by `executeClassic` (`spentToday`) must never exceed the `dailyLimit` in effect when each transfer executed.
- When `dailyLimit == 0`, any `executeClassic` call with `value > 0` reverts with `OverDailyLimit(0)`.
- `executeClassic` always reverts with `ClassicNotAllowed` if `to == address(this)` or `to == address(0)`.

## 4. Sessions Scoped and Expiring (`invariant_sessionsScopedAndExpiring`)

- An active session can only execute calls matching its configured `target` (never `address(this)`), matching `selector` (when `selector != bytes4(0)`), with `call.value <= maxValuePerCall`, cumulative value not exceeding initial `valueBudget`, and strictly before `expiry` (`block.timestamp < expiry`).
- Session `nonce` is strictly monotonic and `valueBudget` is monotonically non-increasing for a given session.
- Calling `setOwner` or `completeRecovery` increments `sessionEpoch`, immediately invalidating all sessions from prior epochs.

## 5. Recovery Delay (`invariant_recoveryDelayEnforced`)

- Only a non-zero `guardian` can initiate recovery via `startRecovery`; all other callers revert with `OnlyGuardian`.
- `pendingRecovery.eta` is always set to `startTimestamp + RECOVERY_DELAY` (`3 days` = `259,200` seconds).
- `completeRecovery` always reverts with `RecoveryNotReady` while `block.timestamp < pendingRecovery.eta`, and reverts with `NoRecovery` when no recovery is pending or after `cancelRecovery`.
