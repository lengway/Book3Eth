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
- Coverage report to be added before final submission.

## Preliminary Findings

| ID | Severity | Title | Status |
| --- | --- | --- | --- |
| I-01 | Informational | `block.timestamp` is used for deadlines and timelocks | Acknowledged |
| I-02 | Informational | Deployment script can deploy mocks when env addresses are omitted | Acknowledged |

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
