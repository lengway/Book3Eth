# Book3 Subgraph

The Graph package for deployed Book3 Sepolia contracts.

Before codegen/build:

1. Deploy contracts.
2. Set the correct network and `startBlock`.
3. Ensure Foundry artifacts exist in `contracts/out`.

Commands:

```shell
npm install
npm run codegen
npm run build
```

Current handler coverage:

- `BookFactory.BookCreated -> Book`
- `BookFactory.BookCreated -> CampaignLookup`
- `BookFactory.BookCreated -> BookCampaign template`
- `BookCampaign.Contributed -> CampaignContribution`
- `BookCampaign.AccessPurchased -> AccessPurchase`
- `RevenueVault.RevenueClaimed -> RevenueClaim`
- `BookMarketFactory.PoolCreated -> MarketPool`
- `BookMarketFactory.PoolCreated -> BookMarketAMM template`
- `BookMarketAMM.Swapped -> MarketSwap`

Sepolia deployment status:

- `BookFactory`, `RevenueVault`, and `BookMarketFactory` are configured for Ethereum Sepolia.
- `startBlock` is set to `10873490`.
