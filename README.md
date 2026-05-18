# Book3

Book3 is an Ethereum/L2 university dApp project for tokenized publishing infrastructure.

Core product flow:

```text
fund -> read -> market
```

- Authors fund books by selling book-specific IP tokens.
- Investors receive proportional exposure to book revenue.
- Readers buy non-transferable NFT access to read published books.
- IP tokens unlock secondary market trading after a 7-day post-funding lock.

See the full project vision:

- `book3_ethereum_project.md`

## Repository

```text
contracts/   Foundry smart contracts
frontend/    React dApp
subgraph/    The Graph indexing package
docs/        Architecture, audit, gas, coverage drafts
```

Sepolia deployment:

```text
deployed + post-deployment verified + Etherscan verified
```

See:

- `docs/deployment-sepolia.md`

## Contracts

```shell
cd contracts
forge build
forge test -vv
```

Current status:

```text
Foundry test suite included; run `forge test -vv` from `contracts/`.
```

## Main Modules

- Funding campaigns
- Book-specific ERC20Votes IP tokens
- Soulbound read access NFT
- Revenue vault and claims
- Constant-product AMM
- ERC4626 protocol vault
- Chainlink-style oracle adapter
- Governor + Timelock
- UUPS upgradeable registry
- Inline Yul benchmark helper

## Documentation

- `docs/architecture.md`
- `docs/audit.md`
- `docs/gas-report.md`
- `docs/coverage.md`
- `docs/implementation-plan.md`
- `docs/deployment-sepolia.md`

## Frontend

```shell
cd frontend
npm install
npm run dev
npm run lint
npm run build
```

Frontend stack:

- React + TypeScript + Vite
- Tailwind CSS
- shadcn/ui
- ReactBits
- wagmi + viem
- TanStack Query

The frontend has separate Fund, Read, Market, and Portfolio routes. It reads deployed Sepolia contracts through viem/wagmi and does not rely on seeded or mock book data.
