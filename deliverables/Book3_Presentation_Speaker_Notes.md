# Book3 Presentation Speaker Notes

Team: Roman Kutbeyev, Alibi Aibekuly, Sultan Abayev

## 1. Opening

Book3 is a tokenized IP publishing protocol. The main product loop is Fund -> Read -> Market: authors raise capital, readers buy access, and investors hold book-specific IP tokens that can receive revenue and later trade.

## 2. Thesis

Do not frame it as an NFT marketplace. Frame it as publishing infrastructure: financing, licensing, revenue accounting, and liquidity are moved on-chain.

## 3. dApp surface

Show that the frontend is multi-route: Fund, Read, Market, Portfolio. Say that empty states are real deployed-contract reads, not local mock data.

## 4. On-chain architecture

Explain module boundaries: BookFactory deploys; BookCampaign owns lifecycle; BookIPToken represents revenue participation; ReadAccessNFT controls access; RevenueVault accounts revenue; BookMarketAMM provides liquidity; Governor and Timelock control protocol actions.

## 5. Contract system

Tie each course component to a product role: ERC20Votes for IP rights, ERC721 for access, ERC4626 for vault module, AMM for secondary market, Chainlink adapter for oracle requirement, UUPS for upgradeability, Yul for gas benchmark, The Graph for indexing.

## 6. State machine

Emphasize that campaign state gates behavior. Funding accepts contributions, Funded enables token claims, Published enables access purchases, Trading enables the market.

## 7. Fund implementation

Talk through `BookFactory.createBook`, payment-token approval, `BookCampaign.contribute`, and `claimIPTokens`. If demoing live, this is the first page to open.

## 8. Read + revenue

Reader calls `buyAccess`. Access NFT is soulbound. Payment revenue is recorded in RevenueVault. IP holders claim independently, so the contract does not loop over holders.

## 9. Market implementation

BookMarketFactory creates one pool per IP token. AMM uses x*y=k, 0.3% fee, LP token accounting, and min-output slippage guards.

## 10. Governance + upgradeability

Governor + ERC20Votes + Timelock demonstrate full proposal lifecycle. UUPS registry demonstrates controlled V1 -> V2 upgrade with storage preservation.

## 11. Oracle + indexing

PriceOracleAdapter rejects stale, incomplete, and invalid Chainlink rounds. Subgraph has entities for books, contributions, access purchases, revenue claims, pools, and swaps.

## 12. Verification

Say the latest local verification passed: 23/23 Foundry tests, frontend lint/build, subgraph codegen/build, browser smoke routes.

## 13. Deployment

Point to `contracts/deployments/11155111.json`. The same addresses are used by docs, frontend, and subgraph.

## 14. Demo path

Recommended order: Home -> Fund -> Read -> Market -> Portfolio -> codebase. In codebase, open contracts/src, contracts/test, subgraph, frontend/src, and deployment artifact.

## 15. Q&A anchor answers

- One token per book: revenue and risk are book-specific.
- Soulbound NFT: access is a license, not a resale collectible.
- Pull revenue: avoids unbounded loops.
- AMM: gives IP token holders liquidity.
- Off-chain content: book files and rich metadata; chain stores rights and money state.

## 16. Closing

Close with: Book3 is a credible mainnet-oriented MVP for community-financed publishing. It combines tokenized funding, reader access, revenue sharing, AMM liquidity, oracle checks, governance, upgradeability, indexing, deployment, and frontend execution.
