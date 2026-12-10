# Audits

**Status: No external security audit has been completed yet.**

Do not deploy or hold significant value on mainnet until an independent audit report is published in this directory.

## Planned Audit Scope

1. **Cryptographic verifier (`MLDSA44Verifier.sol`, `Shake.sol`)**:
   - Line-by-line review against NIST FIPS 204 (ML-DSA-44) and NIST FIPS 202 (SHAKE128/256).
   - Assembly memory safety, bounds checks on `z`, `h`, and `t1` decoding, and `CREATE2` expanded-key equivalence.
2. **Smart account & factory (`DystopiqAccount.sol`, `DystopiqAccountFactory.sol`)**:
   - EIP-1167 clone initialization, EIP-712 domain separation, replay protection, reentrancy, daily-limit accounting, session scoping, and guardian recovery delay.
3. **Registry & governance (`SchemeRegistry.sol`, `PQMultisig.sol`, `DystopiqGovernor.sol`, `DystopiqToken.sol`)**:
   - Timelock bypass checks, council veto (`CANCELLER_ROLE`), and scheme deprecation/disablement transitions.

Completed audit reports and remediation verifications will be committed here as PDFs and Markdown summaries.
