# Book3 Gas Report

Generated with:

```shell
cd contracts
forge snapshot
```

Last run:

- Date: 2026-05-18
- Foundry: forge 1.7.1
- Result: 22 tests passed, 0 failed

Snapshot file:

- `contracts/.gas-snapshot`

Current snapshot:

| Test | Gas |
| --- | ---: |
| `Book3CoreTest.testAccessPurchaseBeforeAllInvestorsClaimStillPreservesRevenueEntitlement` | 4,414,137 |
| `Book3CoreTest.testContributionAfterDeadlineReverts` | 3,697,356 |
| `Book3CoreTest.testCreateBookRegistersCampaignAndToken` | 3,675,551 |
| `Book3CoreTest.testDeterministicDeploymentSameSaltUsesDistinctInitCode` | 7,305,139 |
| `Book3CoreTest.testDuplicateAccessPurchaseReverts` | 4,166,398 |
| `Book3CoreTest.testFundingFailureAllowsRefunds` | 3,747,296 |
| `Book3CoreTest.testReadAccessNftIsNonTransferable` | 4,159,225 |
| `Book3CoreTest.testReaderAccessRecordsRevenueAndUnlocksAuthorEscrow` | 4,536,365 |
| `Book3CoreTest.testRevenueClaimStaysWithHolderAcrossTokenTransfer` | 4,568,418 |
| `Book3CoreTest.testSuccessfulFundingLocksHalfAndLetsInvestorsClaimTokens` | 4,149,304 |
| `Book3CoreTest.testTradingUnlocksAfterSevenDays` | 4,153,879 |
| `Book3GovernanceUpgradeTest.testGovernorRunsProposeVoteQueueExecuteLifecycle` | 8,516,428 |
| `Book3GovernanceUpgradeTest.testRevenueMathYulMatchesSolidityAndUsesLessOrEqualGas` | 86,733 |
| `Book3GovernanceUpgradeTest.testUUPSRegistryUpgradePreservesStorageAndAddsV2Function` | 1,231,610 |
| `Book3ModulesTest.testAmmAddsLiquiditySwapsAndRemovesLiquidity` | 5,536,353 |
| `Book3ModulesTest.testAmmRemoveLiquidityRejectsZeroAmount` | 5,219,911 |
| `Book3ModulesTest.testAmmRemoveLiquidityRespectsSlippageProtection` | 5,423,086 |
| `Book3ModulesTest.testAmmRespectsSlippageProtection` | 5,464,232 |
| `Book3ModulesTest.testOracleAdapterRejectsInvalidAndIncompleteRounds` | 640,060 |
| `Book3ModulesTest.testOracleAdapterScalesPriceAndRejectsStaleData` | 662,313 |
| `Book3ModulesTest.testProtocolVaultDepositsWithdrawsAndPauses` | 1,257,573 |

Included benchmark categories:

- create book campaign,
- contribute,
- claim IP tokens,
- buy access,
- claim revenue,
- AMM swap,
- vault deposit,
- governance vote/queue/execute lifecycle,
- UUPS upgrade,
- Yul/Solidity revenue math comparison.

The project also contains `RevenueMath`, which compares a Solidity revenue-share calculation with an inline Yul equivalent.
