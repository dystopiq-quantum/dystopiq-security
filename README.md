# dystopiq-security

[![Security CI](https://github.com/dystopiq-quantum/dystopiq-security/actions/workflows/security.yml/badge.svg)](https://github.com/dystopiq-quantum/dystopiq-security/actions/workflows/security.yml)

Security documentation, threat model, account invariants, Foundry invariant test suite, and static analysis triage for [Dystopiq](https://github.com/dystopiq-quantum/dystopiq) (`v0.2.0`).

## Contents

- [THREAT_MODEL.md](THREAT_MODEL.md) — assets, classical and quantum attacker models, trust assumptions, and design trade-offs.
- [INVARIANTS.md](INVARIANTS.md) — formal security invariants for `DystopiqAccount`.
- [invariants/](invariants/) — stateful Foundry invariant tests verifying nonce monotonicity, hybrid-only settings, classic daily-limit bounds, scoped expiring sessions, and recovery delay enforcement.
- [TRIAGE.md](TRIAGE.md) — Slither static analysis findings and triage dispositions.
- [slither/](slither/) — committed Slither report from CI.
- [audits/README.md](audits/README.md) — audit status (no external audit yet) and planned audit scope.
- [SECURITY.md](SECURITY.md) — private vulnerability disclosure policy.

## Reproducing Locally

Run Foundry invariant tests:

```bash
forge install foundry-rs/forge-std@v1.17.0 OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vv
```

Run Slither static analysis:

```bash
pip install slither-analyzer
slither . --filter-paths "contracts/lib/|invariants/" --checklist
```

## License

MIT
