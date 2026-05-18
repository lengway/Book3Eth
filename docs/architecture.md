# Book3 Architecture

## Purpose

Book3 is a decentralized publishing protocol with three layers:

- Fund: authors raise capital by selling book-specific IP tokens.
- Read: readers buy non-transferable NFT access to published books.
- Market: investors trade book IP tokens after the post-funding lock period.

## System Context

```mermaid
flowchart TB
    Author[Author] --> Frontend[React dApp]
    Investor[Investor] --> Frontend
    Reader[Reader] --> Frontend
    Frontend --> Wallet[Wallet]
    Frontend --> Subgraph[The Graph]
    Frontend --> Content[Off-chain Content API]
    Content --> Storage[IPFS or Database]
    Wallet --> Contracts[Book3 Contracts on L2]
    Contracts --> Chainlink[Chainlink Price Feeds]
```

## Contract Components

- `BookFactory`: deploys and registers campaigns.
- `BookCampaign`: state machine for funding, publishing, and access sales.
- `BookIPToken`: ERC20Votes/ERC20Permit token per book.
- `ReadAccessNFT`: non-transferable access token.
- `RevenueVault`: revenue accounting and pull-based claims.
- `BookMarketAMM`: secondary market AMM.
- `BookProtocolVault`: ERC4626 vault.
- `BookGovernor`: OpenZeppelin Governor.
- `TimelockController`: delayed executor and treasury/admin owner.
- `BookRegistryV1/V2`: UUPS upgradeability example.
- `PriceOracleAdapter`: Chainlink feed wrapper.

## Critical Flows

### Funding

1. Author creates a campaign through `BookFactory`.
2. Investors contribute payment token to `BookCampaign`.
3. When the goal is reached, 50% goes to author and 50% remains locked.
4. Investors claim book IP tokens.

### Reading

1. Author publishes the funded book.
2. Reader buys access.
3. `ReadAccessNFT` mints a soulbound access NFT.
4. Revenue is recorded in `RevenueVault`.

### Market

1. After 7 days, campaign enables trading.
2. Book IP token transfers unlock.
3. Users trade through `BookMarketAMM`.

### Governance

1. Token holder proposes an action.
2. Holders vote with ERC20Votes checkpoints.
3. Proposal is queued in Timelock.
4. Timelock executes after delay.

## Trust Assumptions

- Timelock controls sensitive protocol actions.
- Authors retain creative control over book content.
- Token holders govern economic expansion, not story direction.
- Off-chain content storage must enforce wallet-based access checks.
- Chainlink feeds are assumed honest but checked for stale data.

## ADR Log

### ADR-001: Use one IP token per book

Context: Book3 should not need a single product token.

Decision: Each book receives its own ERC20Votes/ERC20Permit token.

Consequence: Revenue and governance can be scoped per book, while a small course governance token may still be deployed for protocol-level requirements.

### ADR-002: Use soulbound NFT access

Context: Reader access should not become a speculative collectible market.

Decision: Use non-transferable ERC721 access NFTs.

Consequence: Wallet ownership unlocks reading, while resale is disabled.

### ADR-003: Use pull-based revenue claims

Context: Pushing payments to every token holder is expensive and unsafe.

Decision: Holders claim revenue individually.

Consequence: No unbounded loops over token holders.
