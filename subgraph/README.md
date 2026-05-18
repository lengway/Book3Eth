# Book3 Subgraph

Minimal The Graph scaffold for Book3.

Before codegen/build:

1. Deploy contracts.
2. Replace the placeholder factory address in `subgraph.yaml`.
3. Set the correct network and `startBlock`.
4. Ensure Foundry artifacts exist in `contracts/out`.

Commands:

```shell
npm install
npm run codegen
npm run build
```

Current handler coverage:

- `BookFactory.BookCreated -> Book`

Next handlers:

- `BookCampaign.Contributed -> CampaignContribution`
- `BookCampaign.AccessPurchased -> AccessPurchase`
- `RevenueVault.RevenueClaimed -> RevenueClaim`
- `BookMarketAMM.Swapped -> MarketSwap`
