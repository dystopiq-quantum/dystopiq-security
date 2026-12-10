# Security Policy

## Audit Status

Dystopiq has not yet completed an external security audit. Do not hold significant value in these contracts until an independent audit report is published in `audits/`.

## Reporting a Vulnerability

Please report security vulnerabilities privately. **Do not open a public GitHub issue or pull request for security vulnerabilities.**

- **Security contact:** `[SECURITY_CONTACT_EMAIL]` (to be filled by the maintainer before production launch)
- **PGP key:** `[OPTIONAL_PGP_FINGERPRINT]`

When reporting, please include:

1. Affected contract(s) and function(s).
2. A minimal reproduction (Foundry test preferred).
3. Impact assessment and any suggested mitigation.

We aim to acknowledge reports within 48 hours and coordinate disclosure once a fix is verified.

## Scope

In scope:
- `dystopiq-quantum/dystopiq` (`contracts/src/**` and `sdk/src/**`)
- `dystopiq-quantum/mldsa-evm` (`src/**`)

Out of scope:
- Known trade-offs documented in `THREAT_MODEL.md` (classic daily limit, ECDSA session keys, gas costs).
- Third-party dependencies (`forge-std`, OpenZeppelin Contracts) unless combined with a Dystopiq integration flaw.
