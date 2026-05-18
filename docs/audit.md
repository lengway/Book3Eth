# Book3 Internal Audit Draft

## Scope

Contracts in scope:

- `contracts/src/BookFactory.sol`
- `contracts/src/BookCampaign.sol`
- `contracts/src/BookIPToken.sol`
- `contracts/src/ReadAccessNFT.sol`
- `contracts/src/RevenueVault.sol`
- `contracts/src/BookMarketAMM.sol`
- `contracts/src/BookProtocolVault.sol`
- `contracts/src/BookGovernor.sol`
- `contracts/src/BookRegistryV1.sol`
- `contracts/src/BookRegistryV2.sol`
- `contracts/src/PriceOracleAdapter.sol`
- `contracts/src/RevenueMath.sol`

## Methodology

- Manual review.
- Foundry unit tests.
- Foundry fuzz tests.
- Slither review to be added before final submission.
- Coverage report generated with Foundry.

## Foundry Verification

Last run: 2026-05-18 with forge 1.7.1.

| Command | Result |
| --- | --- |
| `forge fmt --check` | Passed |
| `forge build` | Passed |
| `forge test -vv` | 22 passed, 0 failed |
| `forge coverage --ir-minimum --no-match-coverage "(script\|test)"` | 77.70% lines, 90.28% functions |
| `forge snapshot` | Passed, wrote `contracts/.gas-snapshot` |

## Preliminary Findings

| ID | Severity | Title | Status |
| --- | --- | --- | --- |
| I-01 | Informational | `block.timestamp` is used for deadlines and timelocks | Acknowledged |
| I-02 | Informational | Deployment script can deploy mocks when env addresses are omitted | Acknowledged |
| I-03 | Informational | `createBookDeterministic` can reuse the same salt because init code changes per book | Acknowledged |
| M-01 | Medium | IP token recipient could inherit sender's past revenue during transfer sync | Fixed |

## Fixed Issues

### M-01: Revenue debt sync allowed past revenue transfer

`BookIPToken._update` previously called `RevenueVault.syncHolder` both before and after token balance changes. On a normal transfer, this let the recipient accrue part of the sender's already-earned revenue because the post-transfer sync compared the recipient's new balance against old reward debt.

Fix: `RevenueVault` now exposes `updateHolderDebt` for post-transfer debt-only updates. `BookIPToken` accrues pending revenue before balance changes, then updates reward debt after normal transfers. Minting still calls `syncHolder` after mint so investors who claim IP tokens after early reader revenue preserve their entitlement.

Regression coverage:

- `testRevenueClaimStaysWithHolderAcrossTokenTransfer`
- `testAccessPurchaseBeforeAllInvestorsClaimStillPreservesRevenueEntitlement`

## Centralization Analysis

- `TimelockController` should own protocol-level privileged functions.
- Deployment admin should renounce Timelock admin role after final role setup.
- Authors can publish only their own campaign.
- Factory initially authorizes campaign contracts for NFT minting and revenue recording.

## Governance Attack Notes

- Flash-loan governance risk is reduced by ERC20Votes checkpointing.
- Whale risk remains possible and should be documented.
- Proposal spam is controlled by proposal threshold.
- Timelock bypass is avoided by assigning sensitive ownership to Timelock.

## Oracle Attack Notes

- `PriceOracleAdapter` rejects non-positive prices.
- `PriceOracleAdapter` rejects incomplete rounds.
- `PriceOracleAdapter` rejects stale prices.

## Slither Appendix

To be generated:

```shell
slither .
```

Local status: not re-run in this environment because Slither is not installed.
