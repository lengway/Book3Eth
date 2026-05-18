# Book3 Coverage Draft

Generate coverage:

```shell
cd contracts
forge coverage --ir-minimum --no-match-coverage "(script|test)"
```

Target:

- line coverage >= 90% across `contracts/src`.
- include revert paths for every public/external function.

Current test categories:

- core unit tests,
- module unit tests,
- governance/upgrade tests,
- one fuzz test for Yul/Solidity math equivalence.
