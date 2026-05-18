# Book3 Ethereum dApp - Tokenized IP Publishing Platform

## 1. Project Overview

Book3 is a full-stack decentralized publishing platform built around three product layers:

> **fund -> read -> market**

The platform allows authors to raise funding for books before release, publish finished books to a reader-facing library, and let investors trade book-specific IP tokens on a secondary market.

In this university project version, all on-chain logic is implemented on Ethereum-compatible infrastructure and deployed to an L2 testnet such as Arbitrum Sepolia, Optimism Sepolia, Base Sepolia, or zkSync Sepolia.

Book3 is not an "NFT book" platform. The core idea is:

> Book3 tokenizes book intellectual property cashflow, while readers buy simple non-transferable access licenses.

The system separates three user groups:

- **Authors** upload book projects, define funding terms, receive funding, and later receive revenue.
- **Investors** buy book IP tokens during the funding phase and receive proportional revenue from book sales.
- **Readers** buy NFT-based access to read finished books inside the platform.

---

## 2. Core Idea

Traditional publishing gives authors limited upfront capital and often forces them to depend on publishers, agencies, or personal savings before a book can reach readers.

Book3 introduces a funding model where an author can tokenize the economic upside of a book before release.

The author uploads:

- book title,
- synopsis,
- genre,
- cover,
- first chapter preview,
- funding goal,
- IP token supply,
- expected release timeline.

Investors only see the preview material, mainly the first chapter, and decide whether the book has enough potential to fund.

If the funding goal is reached:

1. The book moves from **Fund** to **Read**.
2. The author receives 50% of the raised funding immediately.
3. The remaining 50% is locked in escrow.
4. Readers can buy non-transferable NFT access to read the book.
5. Revenue from access purchases is distributed to book IP token holders.
6. Once total book sales reach the original funding amount, the locked 50% is unlocked for the author.

After 7 days from the funding end, book IP tokens become tradable on the **Market** section.

---

## 3. Product Structure

Book3 has three main sections.

### 3.1 Fund

The Fund section is where authors launch book campaigns and investors buy book IP tokens.

Main functionality:

- author creates a book funding campaign,
- author defines funding goal and token supply,
- platform tokenizes the book IP into book-specific ERC20 tokens,
- investors buy IP tokens using an accepted payment asset,
- campaign has a funding deadline,
- if funding succeeds, the book is published to Read,
- if funding fails, investors can claim refunds.

The first chapter is available publicly so investors can evaluate the book. The full book is not public during funding.

### 3.2 Read

The Read section is the consumer-facing reading platform.

Main functionality:

- readers browse published books,
- readers connect a wallet,
- readers buy NFT-based access,
- access NFT is bound to the reader wallet,
- access NFT cannot be transferred or resold,
- wallet ownership unlocks the book inside the platform library.

The access NFT is used only as an access-control mechanism. It is not designed as a collectible asset.

### 3.3 Market

The Market section is the secondary market for book IP tokens.

Main functionality:

- investors can trade book IP tokens after the 7-day lock period,
- trading pairs can use ETH, USDT-like test tokens, or other supported ERC20 assets,
- the project includes a constant-product AMM for university requirements,
- users can add/remove liquidity and swap book tokens,
- the interface shows price, liquidity, volume, and user balances.

In the startup version, this can later evolve into a more advanced marketplace. For the university version, a simple AMM is enough and matches the course requirements.

---

## 4. User Roles

### Author

The author is the creator of the book project.

Author actions:

- create a book campaign,
- upload book metadata and first chapter,
- set funding goal and token supply,
- publish final book after successful funding,
- receive unlocked funding,
- withdraw author revenue,
- participate in book-specific governance discussions.

### Investor

The investor funds books during the Fund phase.

Investor actions:

- browse active book campaigns,
- read the first chapter preview,
- buy book IP tokens,
- receive proportional revenue from book sales,
- trade IP tokens on the Market after the lock period,
- vote on book treasury decisions.

### Reader

The reader buys access to finished books.

Reader actions:

- browse published books,
- buy a non-transferable access NFT,
- read unlocked books in the platform,
- view owned library.

### Platform Admin / DAO

For the university project, protocol-level administrative actions are controlled through OpenZeppelin Governor and Timelock.

Admin or governance actions:

- approve platform parameters,
- manage accepted payment assets,
- manage protocol fees,
- pause contracts in emergencies,
- upgrade UUPS contracts through governed flow,
- control treasury-level actions through Timelock.

---

## 5. Ethereum Architecture

Book3 uses Ethereum-compatible smart contracts for funding, tokenization, access control, revenue distribution, marketplace trading, and governance.

Recommended stack:

- **Solidity** for smart contracts,
- **Foundry** for development and tests,
- **OpenZeppelin** for token standards, access control, governance, and upgradeability,
- **React + TypeScript** for frontend,
- **Viem + Wagmi** for Ethereum interactions,
- **MetaMask** wallet connection,
- **The Graph** for indexing platform events,
- **Chainlink Price Feeds** for ETH/USD or payment asset pricing,
- **Arbitrum Sepolia / Optimism Sepolia / Base Sepolia** for L2 deployment.

---

## 6. Smart Contract System

### 6.1 BookFactory

The `BookFactory` creates new book campaigns and their related contracts.

Responsibilities:

- deploy book campaign contracts,
- deploy book IP tokens,
- register all books in the protocol,
- support both CREATE and CREATE2 deployment paths,
- emit events for The Graph indexing.

Why Factory pattern is used:

- every book has separate token and state,
- predictable book addresses can be created with CREATE2,
- frontend and subgraph can discover books through events.

### 6.2 BookCampaign

The `BookCampaign` manages the lifecycle of a single book.

Lifecycle states:

- `Draft`
- `Funding`
- `Funded`
- `Published`
- `TradingEnabled`
- `Cancelled`

Responsibilities:

- store campaign settings,
- accept investor contributions,
- mint book IP tokens,
- check funding success,
- lock 50% of raised funds,
- release 50% to author after funding,
- unlock remaining 50% after sales milestone,
- manage refund logic if campaign fails.

The state machine pattern is important here because campaign behavior changes depending on the phase.

### 6.3 BookIPToken

Each book has its own ERC20 token.

For course requirements, this token should implement:

- `ERC20`,
- `ERC20Permit`,
- `ERC20Votes`.

Purpose:

- represent book IP economic participation,
- determine revenue distribution shares,
- provide voting power for book-specific governance,
- allow secondary market trading after the lock period.

There is no global Book3 main token in this design. Each book has its own IP token.

Example:

- Book title: `The Last Archive`
- Token: `ARCHIVE-IP`
- Supply: `10,000`
- Investor owns: `100 ARCHIVE-IP`
- Investor share: `1%`

### 6.4 ReadAccessNFT

The `ReadAccessNFT` contract mints non-transferable NFTs that unlock reading access.

Standard:

- ERC721 or ERC1155.

Recommended for MVP:

- ERC721-style access NFT per reader per book.

Rules:

- NFT is minted when a reader buys access,
- NFT is bound to the buyer wallet,
- NFT cannot be transferred,
- resale is disabled,
- ownership is checked by frontend/backend before showing full book content.

This is NFT-based access control, not collectible NFT publishing.

### 6.5 RevenueVault

The `RevenueVault` handles book sale revenue and investor payouts.

For course requirements, the project includes an ERC4626 tokenized vault.

Possible use in Book3:

- each book revenue pool is represented as a vault,
- deposits come from access NFT purchases,
- book IP token holders claim revenue based on their share,
- accounting is transparent and testable.

Responsibilities:

- receive reader payment revenue,
- track total revenue per book,
- distribute claimable amounts to IP token holders,
- protect against double-claiming,
- expose accounting data to frontend and subgraph.

### 6.6 BookMarketAMM

The `BookMarketAMM` is a constant-product AMM for trading book IP tokens.

Formula:

> x * y = k

Required features:

- 0.3% swap fee,
- LP tokens,
- slippage protection,
- add liquidity,
- remove liquidity,
- swap exact input,
- preserve constant-product invariant.

Example pairs:

- `BOOK-IP / ETH`
- `BOOK-IP / USDT_TEST`
- `BOOK-IP / USDC_TEST`

Trading is only enabled 7 days after the book funding phase ends.

### 6.7 BookGovernor and Timelock

Governance is included for university requirements and future Book3 expansion.

The project uses:

- OpenZeppelin Governor,
- TimelockController,
- ERC20Votes voting power.

Governance parameters:

- voting delay: 1 day,
- voting period: 1 week,
- quorum: 4%,
- proposal threshold: 1%,
- Timelock delay: 2 days.

Governance scope:

- book treasury usage,
- marketing budget allocation,
- audiobook funding,
- translation proposals,
- platform parameter changes.

Governance does not control the author's story or creative direction.

### 6.8 PriceOracleAdapter

The platform uses Chainlink price feeds for asset pricing.

Responsibilities:

- read ETH/USD or token/USD price feeds,
- check stale prices,
- revert if price is older than allowed threshold,
- provide a clean interface for contracts.

This satisfies the oracle requirement while keeping oracle logic isolated.

### 6.9 UUPS Upgradeable Contract

At least one core contract should be upgradeable through UUPS.

Recommended upgradeable contract:

- `BookProtocol` or `BookFactory`.

Upgrade path:

- V1 supports campaign creation and registry,
- V2 adds improved metadata validation, fee settings, or new event fields.

Upgrades must be controlled by the Timelock, not by a single externally owned account.

### 6.10 Yul Optimization Example

The course requires at least one inline Yul assembly implementation benchmarked against Solidity.

Good candidate:

- optimized proportional revenue calculation,
- optimized percentage split calculation,
- optimized token share calculation.

Example calculation:

```solidity
claimable = totalRevenue * userTokenBalance / totalTokenSupply;
```

The project can include:

- pure Solidity version,
- Yul version,
- gas benchmark comparison.

---

## 7. Fund Flow

### 7.1 Campaign Creation

1. Author connects wallet.
2. Author submits book metadata.
3. Author uploads first chapter preview.
4. Author sets funding goal and IP token supply.
5. `BookFactory` deploys `BookCampaign`.
6. `BookFactory` deploys `BookIPToken`.
7. Campaign becomes visible in the Fund section.

### 7.2 Investor Funding

1. Investor opens a campaign.
2. Investor reads the first chapter preview.
3. Investor contributes accepted payment asset.
4. Smart contract mints or allocates IP tokens.
5. Investor sees token balance and voting power.

### 7.3 Successful Funding

1. Campaign reaches funding goal.
2. Funding state changes to `Funded`.
3. 50% of raised funds becomes withdrawable by the author.
4. 50% remains locked in escrow.
5. Book becomes eligible for publishing to Read.

### 7.4 Failed Funding

1. Campaign deadline passes without reaching funding goal.
2. State changes to `Cancelled`.
3. Investors can claim refunds.
4. IP token trading remains disabled.

---

## 8. Read Flow

1. Reader opens published book page.
2. Reader connects MetaMask.
3. Reader buys access NFT.
4. Payment goes to the book revenue system.
5. Access NFT is minted to reader wallet.
6. Frontend checks wallet ownership.
7. Reader can read the full book in the platform.

The full book file is stored off-chain. The chain stores proof of access and payment state, not the book text itself.

---

## 9. Market Flow

1. Funding ends successfully.
2. A 7-day market lock period starts.
3. After 7 days, trading becomes enabled.
4. Investors can create liquidity pools.
5. Users can swap book IP tokens against supported assets.
6. AMM events are indexed by The Graph.
7. Market UI displays price and liquidity.

This creates a simple secondary market where investors can exit or increase exposure to specific books.

---

## 10. Revenue Distribution

Book revenue comes mainly from Read access purchases.

Example:

- IP token supply: `10`
- 10 token holders own `1` token each
- Book earns `$10`
- each token holder can claim `$1`

Distribution model:

- revenue is received by the `RevenueVault`,
- claimable share is based on token ownership,
- each holder claims independently,
- pull-based payments are used instead of automatic push payments.

Pull-based payments are safer because the contract does not need to loop over all token holders.

---

## 11. Storage Model

Book3 uses hybrid storage.

### On-chain

Stored on Ethereum/L2:

- campaign state,
- funding goal,
- raised amount,
- token supply,
- investor token balances,
- access NFT ownership,
- revenue accounting,
- governance state,
- marketplace liquidity and swaps.

### Off-chain

Stored outside the chain:

- full book files,
- cover images,
- synopsis,
- first chapter preview,
- author profile,
- rich metadata,
- frontend cache.

Recommended storage options:

- IPFS for immutable book metadata and files,
- centralized database for MVP convenience,
- encryption layer for full book content,
- backend API for access-gated reading.

For MVP, a hybrid approach is acceptable:

- metadata hash on-chain,
- content stored off-chain,
- wallet ownership used for access control.

---

## 12. Frontend dApp

The frontend should be built with React and TypeScript.

Required pages:

- Home dashboard,
- Fund campaigns list,
- Campaign detail page,
- Author campaign creation page,
- Read library,
- Book reading page,
- Market page,
- Governance page,
- User portfolio page.

Wallet features:

- MetaMask connection,
- network detection,
- wrong network prompt,
- readable transaction errors,
- balance display,
- voting power display,
- token holdings display.

Required write transactions:

- create campaign,
- fund campaign,
- buy read access NFT,
- claim revenue,
- swap IP tokens,
- vote on proposal.

At least three of these must be fully wired in the UI for the course requirement.

---

## 13. The Graph Indexing

The Graph subgraph indexes Book3 protocol events.

Minimum entities:

- `Book`
- `Campaign`
- `Investor`
- `AccessPurchase`
- `RevenueClaim`
- `MarketPool`
- `Swap`
- `Proposal`

Example indexed queries:

- list active funding campaigns,
- get published books,
- get market pools by book,
- get user portfolio,
- get revenue claims,
- get active governance proposals.

The frontend should use The Graph for at least one full page or section, such as the Fund campaign list or Market activity page.

---

## 14. Security Design

Book3 handles user funds, tokenized revenue, and access rights, so security is a central part of the design.

Security practices:

- Checks-Effects-Interactions for external calls,
- ReentrancyGuard where funds are transferred,
- SafeERC20 for all ERC20 interactions,
- AccessControl or Ownable for privileged functions,
- Pausable emergency controls,
- Timelock for sensitive governance actions,
- no `tx.origin`,
- no `transfer` or `send` for ETH,
- no timestamp-based randomness,
- stale Chainlink price checks.

Key risks:

- fake or low-quality book campaigns,
- malicious author behavior,
- revenue accounting bugs,
- market manipulation,
- governance capture,
- oracle staleness,
- upgrade abuse.

Mitigations:

- author verification in product layer,
- refund path for failed funding,
- locked author escrow,
- pull-based revenue claims,
- Timelock-controlled upgrades,
- limited governance scope,
- clear audit report.

---

## 15. Design Patterns Used

The project intentionally uses these design patterns:

- **Factory Pattern**: deploys book campaigns and book tokens.
- **Proxy / UUPS**: allows controlled protocol upgrades.
- **State Machine**: manages campaign lifecycle.
- **Pull-over-Push Payments**: token holders claim revenue themselves.
- **Access Control**: separates admin, author, pauser, and governance roles.
- **Timelock**: delays sensitive governance actions.
- **Reentrancy Guard**: protects withdrawals, claims, and swaps.
- **Oracle Adapter**: isolates Chainlink feed logic.
- **Pausable / Circuit Breaker**: allows emergency pause.

---

## 16. Course Requirement Mapping

This section maps Book3 to the Blockchain Technologies 2 final project requirements.

### Advanced Solidity

- UUPS upgradeable `BookProtocol` or `BookFactory`.
- `BookFactory` uses CREATE and CREATE2.
- Inline Yul benchmark for revenue share calculation.

### Token Standards

- ERC20Votes + ERC20Permit: book-specific IP tokens.
- ERC721 or ERC1155: non-transferable read access NFT.
- ERC4626: revenue vault or escrow vault.

### DeFi Primitive

- Constant-product AMM for book IP token trading.
- 0.3% fee.
- LP tokens.
- Slippage protection.

### Oracles

- Chainlink price feed integration.
- Staleness check.
- Mock aggregator for tests.

### Indexing

- The Graph subgraph.
- At least 4 entities.
- At least 5 documented GraphQL queries.

### Governance

- OpenZeppelin Governor.
- TimelockController with 2-day delay.
- ERC20Votes voting power.
- Full propose -> vote -> queue -> execute flow.

### Layer 2

- Deploy and verify contracts on an L2 testnet.
- Include L1 vs L2 gas comparison for at least 6 operations.

### Testing

- Foundry test suite.
- Unit tests.
- Fuzz tests.
- Invariant tests.
- Fork tests.
- Coverage report.

### DevOps

- GitHub Actions CI.
- Forge build and tests.
- Forge coverage.
- Slither.
- Solhint.
- Prettier for frontend.

---

## 17. MVP Scope

The university MVP should focus on the core protocol, not the entire future startup vision.

Must-have MVP:

1. Author creates a book campaign.
2. Investors fund the campaign.
3. Book IP tokens are issued.
4. Successful funding locks 50% and releases 50%.
5. Reader buys non-transferable access NFT.
6. Reader revenue enters vault.
7. IP token holders claim proportional revenue.
8. IP tokens become tradable after 7 days.
9. AMM supports swaps and liquidity.
10. Governance proposal can be created, voted, queued, and executed.
11. Subgraph indexes core events.
12. Frontend demonstrates the main flows.

Nice-to-have later:

- author KYC,
- plagiarism detection,
- advanced recommendation system,
- discussion boards,
- book-holder governance forums,
- audiobook funding,
- translation proposals,
- AI narration,
- fiat onboarding.

---

## 18. Future Startup Vision

After the university version, Book3 can grow into a larger platform for tokenized narrative IP.

Future directions:

- better author onboarding,
- curated funding launches,
- reader-first mobile app,
- creator analytics,
- richer secondary markets,
- treasury-funded translations,
- audiobook production,
- physical edition drops,
- fan communities,
- reputation systems for authors and investors,
- expansion into manga, web novels, comics, and visual novels.

Long-term positioning:

> Book3 is an infrastructure layer for community-financed intellectual property.

The university project should prove the technical foundation. The later startup version can focus more on product quality, legal structure, publishing partnerships, and user experience.

---

## 19. Suggested Repository Structure

```text
book3/
  contracts/
    src/
      BookFactory.sol
      BookCampaign.sol
      BookIPToken.sol
      ReadAccessNFT.sol
      RevenueVault.sol
      BookMarketAMM.sol
      BookGovernor.sol
      PriceOracleAdapter.sol
    test/
    script/
  frontend/
    src/
      pages/
      components/
      hooks/
      wagmi/
  subgraph/
    schema.graphql
    subgraph.yaml
    src/
  docs/
    architecture.md
    audit.md
    gas-report.md
    coverage.md
  README.md
```

---

## 20. Critical User Flows

### Flow 1: Author Creates Campaign

```mermaid
sequenceDiagram
    actor Author
    participant Frontend
    participant Factory as BookFactory
    participant Campaign as BookCampaign
    participant Token as BookIPToken
    participant Graph as The Graph

    Author->>Frontend: Submit book data and funding settings
    Frontend->>Factory: createBook(...)
    Factory->>Campaign: Deploy campaign
    Factory->>Token: Deploy book IP token
    Factory-->>Frontend: Return book address
    Factory-->>Graph: Emit BookCreated event
```

### Flow 2: Reader Buys Access

```mermaid
sequenceDiagram
    actor Reader
    participant Frontend
    participant NFT as ReadAccessNFT
    participant Vault as RevenueVault
    participant Content as Off-chain Content API

    Reader->>Frontend: Buy book access
    Frontend->>NFT: mintAccess(bookId)
    NFT->>Vault: Forward payment revenue
    NFT-->>Frontend: Access NFT minted
    Frontend->>Content: Request full book with wallet proof
    Content-->>Frontend: Return book content if access is valid
```

### Flow 3: Investor Claims Revenue

```mermaid
sequenceDiagram
    actor Investor
    participant Frontend
    participant Token as BookIPToken
    participant Vault as RevenueVault

    Investor->>Frontend: Open portfolio
    Frontend->>Token: Read IP token balance
    Frontend->>Vault: Read claimable revenue
    Investor->>Frontend: Claim revenue
    Frontend->>Vault: claim(bookId)
    Vault->>Token: Check holder share
    Vault-->>Investor: Transfer claimable funds
```

### Flow 4: Governance Proposal

```mermaid
sequenceDiagram
    actor Holder
    participant Frontend
    participant Governor
    participant Timelock
    participant Treasury

    Holder->>Frontend: Create proposal
    Frontend->>Governor: propose(...)
    Holder->>Governor: castVote(...)
    Governor->>Timelock: queue(...)
    Timelock->>Treasury: execute after delay
```

---

## 21. Architecture Diagram

```mermaid
flowchart TB
    User[Users: Authors, Investors, Readers] --> FE[React dApp]
    FE --> Wallet[MetaMask / WalletConnect]
    FE --> Graph[The Graph Subgraph]
    FE --> API[Off-chain Content API]
    API --> Storage[IPFS / Database / Encrypted Book Files]

    Wallet --> Factory[BookFactory UUPS]
    Factory --> Campaign[BookCampaign]
    Factory --> Token[BookIPToken ERC20Votes]
    Campaign --> Vault[RevenueVault ERC4626]
    Campaign --> Access[ReadAccessNFT Non-transferable]
    Token --> AMM[BookMarketAMM]
    Token --> Governor[BookGovernor]
    Governor --> Timelock[TimelockController]
    Timelock --> Treasury[Book Treasury]
    AMM --> Oracle[Chainlink Price Feed Adapter]

    Factory --> Graph
    Campaign --> Graph
    Access --> Graph
    Vault --> Graph
    AMM --> Graph
    Governor --> Graph
```

---

## 22. Final Positioning

Book3 is a decentralized publishing and funding protocol where:

- authors raise capital before publication,
- investors receive book-specific IP tokens,
- readers buy simple access NFTs,
- book revenue is distributed on-chain,
- IP tokens can trade on a secondary market,
- governance manages economic expansion without taking creative control from authors.

For the university project, Book3 demonstrates a complete Ethereum dApp:

- smart contracts,
- token standards,
- DeFi primitive,
- oracle integration,
- governance,
- indexing,
- frontend,
- L2 deployment,
- testing,
- audit documentation.

For the future startup, Book3 can become a serious platform for community-financed books and narrative IP.
