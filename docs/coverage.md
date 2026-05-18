# Book3 Coverage Report

Generated with:

```shell
cd contracts
forge coverage --ir-minimum --no-match-coverage "(script|test)"
```

Last run:

- Date: 2026-05-18
- Foundry: forge 1.7.1
- Result: 22 tests passed, 0 failed

Target:

- line coverage >= 90% across `contracts/src`.
- include revert paths for every public/external function.

Current totals:

| Metric | Coverage |
| --- | ---: |
| Lines | 77.70% (317/408) |
| Statements | 77.17% (311/403) |
| Branches | 28.38% (21/74) |
| Functions | 90.28% (65/72) |

Per-file summary:

| File | Lines | Statements | Branches | Functions |
| --- | ---: | ---: | ---: | ---: |
| `BookCampaign.sol` | 78.22% | 80.00% | 15.00% | 90.00% |
| `BookFactory.sol` | 96.00% | 96.55% | 33.33% | 100.00% |
| `BookGovernor.sol` | 90.00% | 89.47% | 100.00% | 90.00% |
| `BookIPToken.sol` | 78.05% | 76.60% | 27.27% | 85.71% |
| `BookMarketAMM.sol` | 65.08% | 67.14% | 33.33% | 75.00% |
| `BookProtocolVault.sol` | 80.00% | 66.67% | 100.00% | 100.00% |
| `BookRegistryV1.sol` | 57.14% | 48.15% | 16.67% | 77.78% |
| `BookRegistryV2.sol` | 100.00% | 100.00% | 100.00% | 100.00% |
| `PriceOracleAdapter.sol` | 89.47% | 85.71% | 80.00% | 100.00% |
| `ReadAccessNFT.sol` | 90.00% | 89.47% | 50.00% | 100.00% |
| `RevenueMath.sol` | 37.50% | 28.57% | 0.00% | 100.00% |
| `RevenueVault.sol` | 85.25% | 83.64% | 25.00% | 100.00% |

Current test categories:

- core unit tests,
- module unit tests,
- governance/upgrade tests,
- one fuzz test for Yul/Solidity math equivalence.

Recently added edge coverage:

- access purchase before every investor claims IP tokens,
- duplicate access purchase revert,
- contribution after funding deadline,
- deterministic campaign deployment with repeated salt and distinct init code,
- AMM remove-liquidity invalid amount and slippage protection.

Notes:

- The project does not yet meet the 90% line coverage target.
- Largest coverage gaps are `BookRegistryV1`, `BookMarketAMM`, `RevenueMath`, branch paths in `BookCampaign`, and revert/authority branches across modules.
- `--ir-minimum` emitted source-mapping warnings, so coverage should be treated as directional until a non-IR run is possible.
