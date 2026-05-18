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
frontend/    React dApp shell
subgraph/    The Graph indexing scaffold
docs/        Architecture, audit, gas, coverage drafts
```

Planned:

```text
deployment/  Verified L2 deployment artifacts and live subgraph endpoint
```

Current focus:

```text
contracts + backend indexing + subgraph + reports
```

Out of current scope:

```text
custom MCP server
new frontend feature work
L2 deployment until the final phase
```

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

The frontend is currently a shell/demo surface. Active work is concentrated on contracts, tests, reports, and subgraph coverage.
