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
| `Book3CoreTest.testAccessPurchaseBeforeAllInvestorsClaimStillPreservesRevenueEntitlement` | 4,498,278 |
| `Book3CoreTest.testContributionAfterDeadlineReverts` | 3,783,515 |
| `Book3CoreTest.testCreateBookRegistersCampaignAndToken` | 3,761,653 |
| `Book3CoreTest.testDeterministicDeploymentSameSaltUsesDistinctInitCode` | 7,477,612 |
| `Book3CoreTest.testDuplicateAccessPurchaseReverts` | 4,251,994 |
| `Book3CoreTest.testFundingFailureAllowsRefunds` | 3,833,319 |
| `Book3CoreTest.testReadAccessNftIsNonTransferable` | 4,244,910 |
| `Book3CoreTest.testReaderAccessRecordsRevenueAndUnlocksAuthorEscrow` | 4,620,141 |
| `Book3CoreTest.testRevenueClaimStaysWithHolderAcrossTokenTransfer` | 4,651,680 |
| `Book3CoreTest.testSuccessfulFundingLocksHalfAndLetsInvestorsClaimTokens` | 4,233,910 |
| `Book3CoreTest.testTradingUnlocksAfterSevenDays` | 4,238,373 |
| `Book3GovernanceUpgradeTest.testGovernorRunsProposeVoteQueueExecuteLifecycle` | 8,710,309 |
| `Book3GovernanceUpgradeTest.testRevenueMathYulMatchesSolidityAndUsesLessOrEqualGas` | 86,727 |
| `Book3GovernanceUpgradeTest.testUUPSRegistryUpgradePreservesStorageAndAddsV2Function` | 1,261,758 |
| `Book3ModulesTest.testAmmAddsLiquiditySwapsAndRemovesLiquidity` | 5,632,929 |
| `Book3ModulesTest.testAmmRemoveLiquidityRejectsZeroAmount` | 5,318,744 |
| `Book3ModulesTest.testAmmRemoveLiquidityRespectsSlippageProtection` | 5,521,123 |
| `Book3ModulesTest.testAmmRespectsSlippageProtection` | 5,562,186 |
| `Book3ModulesTest.testOracleAdapterRejectsInvalidAndIncompleteRounds` | 644,800 |
| `Book3ModulesTest.testOracleAdapterScalesPriceAndRejectsStaleData` | 666,989 |
| `Book3ModulesTest.testProtocolVaultDepositsWithdrawsAndPauses` | 1,293,636 |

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
