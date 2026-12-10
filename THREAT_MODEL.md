# Threat Model

This document describes the security model for the Dystopiq protocol (`dystopiq@v0.2.0`), a hybrid post-quantum smart account system for Elysium (the Hyperliquid L2 by Kinetiq).

## 1. Assets

- **Account native balance and ERC-20/ERC-721/ERC-1155 holdings** stored at `DystopiqAccount` clone addresses.
- **Account control state**: `owner` (ECDSA address), `pqAlgId`, `pqKeyHash`, `dailyLimit`, `guardian`, `pendingRecovery`, and `sessionEpoch` / `_sessions`.
- **Protocol governance and scheme registry**: `SchemeRegistry` verifier mappings, `TimelockController`, `DystopiqGovernor`, `PQMultisig` council, and `DystopiqToken` (`DYSQ`) treasury supply.
- **Expanded key bytecode**: `CREATE2`-deployed SSTORE2-style data contracts in `MLDSA44Verifier` caching matrix rows `A_i` and `NTT(t1_i * 2^d)`.

## 2. Attackers

### Classical Attackers
- **Unauthenticated network adversary**: can submit arbitrary transactions, front-run or replay signatures, send malformed calldata, or attempt reentrancy through external call targets.
- **Compromised relayer**: submits `executeHybrid` transactions on behalf of users; can observe mempool signatures and attempt to alter `call`, `fee`, `deadline`, or replay prior nonces.
- **Compromised session key**: holds an active ECDSA session key authorized by the owner; attempts to escalate privileges, call `address(this)`, call unauthorized targets/selectors, exceed `maxValuePerCall` or `valueBudget`, or act after `expiry`.
- **Compromised ECDSA owner key (without PQ key)**: holds the owner's ECDSA private key; can execute `executeClassic` up to `dailyLimit` per 24-hour window, but cannot forge `executeHybrid` or change account settings.
- **Compromised guardian**: can call `startRecovery` to propose new keys, starting the `RECOVERY_DELAY` (3 days / 259,200 seconds) countdown, during which the owner can call `cancelRecovery` via `executeHybrid`.

### Quantum Attackers (CRQC)
- **Cryptographically Relevant Quantum Computer (CRQC)** capable of running Shor's algorithm against secp256k1 to recover any exposed ECDSA private key from its on-chain public key:
  - Can forge arbitrary ECDSA signatures for `owner`, any active session key, and any ECDSA-based `DystopiqGovernor` voter.
  - Cannot forge ML-DSA-44 (NIST FIPS 204) signatures, which rely on Module-LWE and Module-SIS hardness assumptions.
  - Therefore cannot pass `executeHybrid`, cannot modify account settings (`setOwner`, `rotatePQKey`, `setDailyLimit`, `setGuardian`, `authorizeSession`, `cancelRecovery`), and cannot override a `PQMultisig` security council veto on `TimelockController`.

## 3. Trust Assumptions

- **Cryptographic primitives**: ML-DSA-44 (NIST FIPS 204) and SHAKE128/SHAKE256 (NIST FIPS 202) remain secure against both classical and quantum adversaries; Keccak-256 remains collision- and preimage-resistant.
- **EVM execution environment**: Elysium executes EVM opcodes (`CREATE2`, `EXTCODECOPY`, `CALL`, `STATICCALL`, `block.timestamp`) faithfully and does not allow block timestamp manipulation exceeding standard L2 sequencer bounds relative to `RECOVERY_DELAY` (3 days) and `SchemeRegistry.delay` (48 hours recommended).
- **Guardian liveness and owner monitoring**: If a guardian is configured, the owner is expected to monitor `RecoveryStarted` events within the 3-day `RECOVERY_DELAY` window and cancel unauthorized recoveries via `executeHybrid`.
- **Governance and timelock monitoring**: `SchemeRegistry` upgrades pass through both `TimelockController` (`TIMELOCK_DELAY`) and `SchemeRegistry` (`REGISTRY_DELAY`), with `PQMultisig` holding `CANCELLER_ROLE` to veto malicious proposals.

## 4. Known Trade-offs (By Design)

Carried over from `protocol/SECURITY.md`:

- **Classic path (`executeClassic`)**: Accepts ECDSA alone for native-coin transfers up to `dailyLimit` per 24-hour rolling window (`dayStart + 1 days`). A quantum attacker who breaks ECDSA can drain at most `dailyLimit` per day. Setting `dailyLimit` to `0` disables the classic path completely.
- **Session keys (`executeSession`)**: Session keys use ECDSA for low-latency execution and are scoped to a single `target` (never `address(this)`), an optional 4-byte `selector`, `maxValuePerCall`, `valueBudget`, and `expiry`. Granting wildcard selector `0x00000000` on token contracts is unsafe and discouraged.
- **Verification gas**: ML-DSA-44 verification costs approximately 4.8M gas with an expanded key and 19.5M gas without expansion. Keys should be expanded (`MLDSA44Verifier.expandKey`) once per key across rows `0..3`.
- **Expanded key storage**: Expanded key rows are deterministically derived from `publicKey` and deployed via `CREATE2` with a leading `STOP` (`0x00`) opcode. Anyone may expand a key permissionlessly; row data cannot be substituted and is strictly an optimization of the stateless raw-key path.
- **Token governance**: `DystopiqGovernor` uses ECDSA-based `DYSQ` voting. To protect against classical or quantum governance capture, `PQMultisig` holds the timelock `CANCELLER_ROLE` as a post-quantum veto, and `SchemeRegistry` enforces its own independent timelock delay.
