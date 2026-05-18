# Book3 Final Project Report

**Project:** Book3 - Tokenized IP Publishing Protocol  
**Course:** Blockchain Technologies 2 Final Project  
**Network:** Ethereum Sepolia, chain ID `11155111`  
**Date:** 2026-05-18  
**Team:** Roman Kutbeyev, Alibi Aibekuly, Sultan Abayev  

## Executive Summary

Book3 is a full-stack decentralized publishing protocol built around one clear product loop: **Fund -> Read -> Market**. The protocol lets authors raise capital before publishing, gives investors book-specific IP tokens with revenue participation, lets readers buy non-transferable NFT access to finished books, and opens a secondary market for book IP tokens through a constant-product AMM.

The project is built as a production-oriented dApp MVP. It includes a deployed and verified smart contract system, a React + TypeScript frontend, a The Graph indexing package, Foundry verification, deployment artifacts, gas reporting, and internal security documentation. The implementation demonstrates the core Blockchain Technologies 2 domains in one coherent protocol rather than as isolated checklist examples.


## Team Ownership

| Team Member | Primary Contribution Area |
| --- | --- |
| Roman Kutbeyev | Smart contract architecture, deployment flow, protocol integration. |
| Alibi Aibekuly | Frontend dApp flow, wallet interactions, presentation/demo preparation. |
| Sultan Abayev | Testing, documentation, subgraph and protocol verification support. |

## Product Thesis

Publishing has a capital problem: authors need funding before a book reaches readers, while readers usually only arrive after the work is finished. Book3 turns this into an on-chain market:

- **Authors** launch funding campaigns and retain creative control.
- **Investors** back specific books and receive book IP tokens.
- **Readers** buy simple access, not speculative collectibles.
- **Revenue** flows transparently to IP token holders.
- **Markets** allow book exposure to become liquid after the lock period.

Book3 is not an NFT book marketplace. It is infrastructure for community-financed intellectual property.

## Protocol Status

The current system is deployed on Ethereum Sepolia and is wired into the frontend. Empty states in the interface are real on-chain states, not local mock data.

| Area | Status |
| --- | --- |
| Smart contracts | Deployed and verified |
| Frontend dApp | Multi-route React app connected to deployed contracts |
| Deployment artifact | `contracts/deployments/11155111.json` |
| Post-deployment verification | Passed |
| Tests | Foundry suite passing |
| Subgraph | Codegen and build passing |
| Browser smoke test | Main dApp routes load cleanly |

## User-Facing Product

The frontend is organized as a real dApp with separate product areas:

### Fund

Authors create funding campaigns with metadata, funding goal, IP token supply, duration, and access price. Investors approve Sepolia USDC, contribute to campaigns, and later claim book IP tokens.

### Read

Published books become available to readers. A reader buys access through a state-changing transaction and receives a non-transferable access NFT. This NFT is an access-control primitive, not a collectible resale asset.

### Market

Once trading is enabled, a market pool can be created for a book IP token. Liquidity providers can add liquidity, and users can swap Sepolia USDC for book IP tokens through the AMM.

### Portfolio

Wallet-specific protocol state is surfaced in one place: read access ownership and claimable revenue.

## Smart Contract Architecture

Book3 is composed of focused modules with clear responsibilities.

| Contract | Role |
| --- | --- |
| `BookFactory` | Creates and registers books, campaigns, and IP tokens. |
| `BookCampaign` | Manages the book lifecycle: funding, publishing, access sales, refunds, and trading unlock. |
| `BookIPToken` | ERC20Permit + ERC20Votes token representing book-specific economic participation. |
| `ReadAccessNFT` | Soulbound ERC721 access token for readers. |
| `RevenueVault` | Pull-based revenue accounting and proportional claims. |
| `BookMarketAMM` | Constant-product AMM with LP tokens, 0.3% fee, and slippage protection. |
| `BookMarketFactory` | Creates one AMM pool per book IP token. |
| `BookProtocolVault` | ERC4626 vault module. |
| `PriceOracleAdapter` | Chainlink-compatible oracle wrapper with stale-price protection. |
| `BookGovernor` | OpenZeppelin Governor for proposal lifecycle. |
| `TimelockController` | Delayed execution layer for governed actions. |
| `BookRegistryV1/V2` | UUPS upgradeability path with storage-preserving upgrade test. |
| `RevenueMath` | Pure Solidity vs inline Yul benchmark for revenue-share math. |

## Architecture Diagram

```mermaid
flowchart TB
  Author --> Frontend[React dApp]
  Investor --> Frontend
  Reader --> Frontend
  Frontend --> Wallet[MetaMask / Wallet]
  Frontend --> Graph[The Graph]
  Frontend --> Content[Off-chain content / IPFS]

  Wallet --> Factory[BookFactory]
  Factory --> Campaign[BookCampaign]
  Factory --> Token[BookIPToken]
  Campaign --> Access[ReadAccessNFT]
  Campaign --> Revenue[RevenueVault]
  Token --> Market[BookMarketAMM]
  MarketFactory[BookMarketFactory] --> Market
  Governor[BookGovernor] --> Timelock[TimelockController]
  Campaign --> Oracle[PriceOracleAdapter / Chainlink]
```

## Critical User Flows

### 1. Author Creates a Book Campaign

1. Author connects wallet.
2. Author submits book metadata and campaign parameters.
3. Frontend calls `BookFactory.createBook(...)`.
4. Factory deploys a campaign and IP token.
5. `BookCreated` event exposes the book to frontend and indexer flows.

### 2. Investor Funds the Campaign

1. Investor opens the campaign.
2. Investor approves Sepolia USDC.
3. Investor calls `contribute(amount)`.
4. Campaign records contribution and token allocation.
5. Investor claims book IP tokens after the funding conditions are satisfied.

### 3. Reader Buys Access

1. Author publishes final metadata.
2. Reader approves the access price.
3. Reader calls `buyAccess()`.
4. Access NFT is minted to the reader wallet.
5. Revenue is recorded in `RevenueVault` for IP token holders.

### 4. Market Opens for IP Tokens

1. Trading unlocks after the protocol-defined lifecycle condition.
2. `BookMarketFactory` creates a pool for the IP token.
3. LPs provide book tokens and Sepolia USDC.
4. Traders swap through the AMM with slippage protection.
5. Pool and swap events are available for indexing.

## Technical Requirement Coverage

| Course Domain | Book3 Implementation |
| --- | --- |
| Advanced Solidity | Factory deployment, CREATE2 path, UUPS registry upgrade, inline Yul benchmark. |
| Token Standards | ERC20Permit/ERC20Votes IP tokens, ERC721 soulbound access NFT, ERC4626 vault. |
| DeFi Primitive | Custom constant-product AMM with fee, LP token, liquidity operations, and swap slippage guards. |
| Oracle Integration | Chainlink-style price feed adapter with stale, invalid, and incomplete round protection. |
| Governance | OpenZeppelin Governor + TimelockController with end-to-end lifecycle test. |
| Indexing | The Graph schema, mappings, dynamic templates for campaigns and AMM pools. |
| Deployment | Reproducible Foundry scripts and verified Sepolia addresses. |
| Frontend | Wallet connection, network detection, contract reads, and multiple state-changing write flows. |
| Testing | Foundry unit, edge, governance, upgrade, AMM, oracle, vault, and fuzz-style math tests. |
| Documentation | Architecture, audit notes, deployment report, gas report, coverage report, README, final report. |

## Deployment Summary

The protocol deployment is stored in `contracts/deployments/11155111.json`.

| Contract | Address |
| --- | --- |
| BookFactory | `0x33f1E3b07A6FbCdb77585296E280406E80d755Bc` |
| ReadAccessNFT | `0x54163EA0cE1AB9434720d469Cec1eD77BC0db5be` |
| RevenueVault | `0xEC6969E56fe722367D5AF98E12e29Cd4eC8a4453` |
| BookProtocolVault | `0x5118C25013dDa895197DB99ce77C53Fa0BF8Cf60` |
| PriceOracleAdapter | `0x0520a0DB5E8429f7C445ad16800A7a1918f68194` |
| RevenueMath | `0x82eaA9AAb643682Ec12A3aCF5922553F4DcD8D51` |
| BookMarketFactory | `0xEf27b57Fc6E2B144Ec60cC7F3491f3a67d62446B` |
| BookRegistry Implementation | `0x9ECcAc7CAD562550660fD1B4147E84f004E410B7` |
| BookRegistry Proxy | `0x5875b97e91E19E3b3927ad11F5B09C4DDcc41610` |
| Governance Token | `0x33e3486eA052A66e1961750Fd266DB77d3E221BF` |
| TimelockController | `0xFE925eDcCE954742a0c8564A3F85211F0EBa855C` |
| BookGovernor | `0xc35dE62C1147E2799E037a423D5fb4680394C495` |

External dependencies:

- Sepolia USDC: `0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238`
- Chainlink ETH/USD feed: `0x694AA1769357215DE4FAC081bf1f309aDC325306`

## Verification Results

Latest local verification pass:

| Check | Result |
| --- | --- |
| `forge test -vv` | 23 passed, 0 failed |
| `forge snapshot` | Passed |
| `npm run lint` in frontend | Passed |
| `npm run build` in frontend | Passed |
| `npm run codegen` in subgraph | Passed |
| `npm run build` in subgraph | Passed |
| Browser route smoke test | Passed |

## Security Posture

Book3 uses multiple defensive patterns that match the protocol's risk profile:

- Pull-based claims avoid looping over token holders.
- Revenue accounting is synchronized around IP token transfers.
- Soulbound access NFTs prevent access resale and secondary speculation.
- Oracle reads reject stale, incomplete, or non-positive price data.
- Timelock-controlled governance creates a delay before sensitive execution.
- AMM operations use slippage protection.
- The design separates creative control from economic governance.

### Fixed Vulnerability Case Study

A revenue accounting issue was identified and fixed during development. The old transfer sync path could allow a recipient of IP tokens to inherit revenue that economically belonged to the previous holder. The fix separates pending revenue accrual from post-transfer reward debt updates. Regression tests now verify that revenue stays with the correct holder and that access-sale revenue remains claimable even when token claims happen later.

## Design Patterns Used

| Pattern | Why It Matters in Book3 |
| --- | --- |
| Factory Pattern | Every book needs isolated campaign and token state. |
| UUPS Proxy | Registry upgrade path demonstrates controlled protocol evolution. |
| State Machine | Campaign behavior changes across funding, publishing, and trading phases. |
| Pull Payments | Revenue claims remain scalable and avoid unbounded payout loops. |
| Timelock | Governance execution is delayed and auditable. |
| Oracle Adapter | Chainlink feed handling is isolated and testable. |
| Access Control | Author and governance permissions remain explicit. |
| Reentrancy/CEI Discipline | Fund and market flows are structured around safe external interactions. |

## Demo Plan

1. Open the dApp home page and show live Sepolia contract addresses.
2. Go to Fund and create a new campaign.
3. Explain how `BookFactory` deploys campaign and token contracts.
4. Approve USDC and contribute to the campaign.
5. Show investor claim flow for IP tokens.
6. Publish the book and move to Read.
7. Buy read access and explain the soulbound NFT model.
8. Move to Market and explain AMM pool creation and trading unlock.
9. Open the codebase: contracts, tests, subgraph, deployment artifact, frontend routes.
10. Close with the thesis: Book3 turns book publishing into community-financed IP infrastructure.

## Conclusion

Book3 demonstrates a cohesive full-stack decentralized protocol: tokenized funding, NFT access control, revenue sharing, AMM liquidity, oracle integration, governance, upgradeability, indexing, deployment, and a working frontend. The project is technically broad but still product-driven: every blockchain component supports the same user story of funding, reading, and trading book IP.

The result is a credible MVP foundation for a mainnet-oriented publishing protocol.
