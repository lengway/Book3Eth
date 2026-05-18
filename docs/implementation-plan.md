# Book3 Implementation Plan

## Goal

Bring Book3 from a contracts-first prototype to a submission-ready Ethereum/L2 dApp MVP.

## Must-Have Scope

1. Smart contracts compile, test, and document core flows.
2. Frontend demonstrates Fund, Read, Market, Portfolio, and Governance flows.
3. Frontend uses React, TypeScript, shadcn/ui, and ReactBits components.
4. Deployment scripts produce verified address artifacts.
5. Documentation contains real coverage, gas, and audit output, not placeholders.

## Phase 1 - Contract Hardening

- Fix revenue accounting so token transfers cannot steal past revenue.
- Add regression tests for revenue entitlement before and after IP token transfers.
- Add edge tests:
  - access purchase before all investors claim IP tokens,
  - duplicate access purchase,
  - contribution after deadline,
  - deterministic deployment salt collision,
  - AMM remove-liquidity edge cases.
- Run:
  - `forge fmt --check`
  - `forge build`
  - `forge test -vv`
  - `forge coverage --ir-minimum --no-match-coverage "(script|test)"`

## Phase 2 - Security And Reports

- Run Slither and append results to `docs/audit.md`.
- Generate real coverage numbers and replace `docs/coverage.md`.
- Generate gas snapshots and replace `docs/gas-report.md`.
- Add a short threat model:
  - revenue accounting,
  - author escrow,
  - governance capture,
  - oracle staleness,
  - upgrade authority,
  - AMM manipulation.

## Phase 3 - Frontend MVP

Stack:

- Vite
- React
- TypeScript
- Tailwind CSS
- shadcn/ui
- ReactBits via shadcn registry
- wagmi
- viem
- TanStack Query

Pages/sections:

- Dashboard with project status and contract configuration.
- Fund campaign list.
- Campaign detail flow:
  - approve payment token,
  - contribute,
  - claim IP tokens.
- Author flow:
  - create book,
  - publish final metadata.
- Read flow:
  - buy read access NFT,
  - show owned access.
- Market flow:
  - show pool metrics,
  - add/remove liquidity,
  - swap.
- Portfolio:
  - token holdings,
  - claimable revenue,
  - claim action.
- Governance:
  - proposal lifecycle explanation,
  - proposal list placeholder,
  - vote action after deployed addresses exist.

shadcn/ui requirements:

- Use shadcn components for buttons, cards, forms, tabs, badges, dialogs, sheets, and toast notifications.
- Keep custom UI tokens in `src/index.css`.

ReactBits requirements:

- Install ReactBits components with the shadcn registry command.
- Use ReactBits for at least:
  - hero heading animation,
  - one interactive/animated metric or market component.
- Keep installed ReactBits source in the repo for review.

## Phase 4 - Deployment

- Deploy to one L2 testnet:
  - Base Sepolia, Optimism Sepolia, or Arbitrum Sepolia.
- Save `contracts/deployments/<chain-id>.json`.
- Fill frontend `.env` values:
  - `VITE_BOOK_FACTORY_ADDRESS`
  - `VITE_REVENUE_VAULT_ADDRESS`
  - `VITE_SUBGRAPH_URL`
- Run `VerifyDeployment.s.sol`.
- Verify contracts in explorer if supported.

## Phase 5 - Subgraph

Minimum entities:

- `Book`
- `Campaign`
- `Investor`
- `AccessPurchase`
- `RevenueClaim`
- `MarketPool`
- `Swap`
- `Proposal`

Minimum indexed flows:

- book creation,
- contribution,
- access purchase,
- revenue claim,
- market swap.

## Current Status

- Contract revenue accounting has been revised to use accumulated revenue per share.
- A frontend shell exists in `frontend/`.
- shadcn/ui is initialized.
- ReactBits `SplitText` is installed through the shadcn registry.
- Frontend lint and production build pass.

## Known Blockers

- Foundry is not available in the current Windows PATH, so contract build/tests were not re-run locally.
- No L2 deployment JSON exists yet.
- Coverage, gas, and Slither reports still need real command output.
