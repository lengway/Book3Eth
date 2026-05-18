# Book3 Implementation Plan

## Goal

Bring Book3 from a contracts-first prototype to a submission-ready Ethereum/L2 dApp MVP.

## Must-Have Scope

1. Smart contracts compile, test, and document core flows.
2. Frontend demonstrates Fund, Read, Market, and Portfolio flows from deployed contracts.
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
  - deterministic deployment repeated-salt behavior,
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
  - deployed Governor and Timelock addresses documented,
  - proposal lifecycle covered in contracts and docs.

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

- Ethereum Sepolia deployment completed.
- `contracts/deployments/11155111.json` saved.
- `VerifyDeployment.s.sol` passed.
- All deployed contracts are verified on Etherscan.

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
- pool creation,
- market swap.

## Current Status

- Contract revenue accounting has been revised to use accumulated revenue per share.
- Revenue debt sync across IP token transfers has been fixed so recipients cannot inherit sender past revenue.
- Contract tests now include additional edge coverage for:
  - access purchase before all investors claim IP tokens,
  - duplicate access purchase,
  - contribution after deadline,
  - deterministic deployment with repeated salt and distinct init code,
  - AMM remove-liquidity zero amount and slippage protection.
- Foundry was installed locally under `.tools/foundry` for this workspace because WSL is not available on the machine.
- `forge fmt --check`, `forge build`, `forge test -vv`, `forge coverage --ir-minimum --no-match-coverage "(script|test)"`, and `forge snapshot` have been run.
- Current test result: 22 passed, 0 failed.
- Current coverage: 77.70% lines, 77.17% statements, 28.38% branches, 90.28% functions.
- Contracts have been deployed to Ethereum Sepolia.
- Post-deployment verification script passed.
- 11 deployed contracts were verified on Etherscan.
- A frontend shell exists in `frontend/`.
- shadcn/ui is initialized.
- ReactBits `SplitText` is installed through the shadcn registry.
- Frontend lint and production build were previously recorded as passing, but frontend work is no longer the active focus.
- Subgraph handlers exist for book creation, campaign contributions, access purchases, revenue claims, and AMM swaps.
- MCP server is out of scope for the current project direction.
- Frontend feature work is currently deprioritized; the active focus is contracts, backend indexing, subgraph, and reports.

## Known Blockers

- WSL is not installed and `wsl --install` did not complete from this environment.
- Foundry is installed locally at `.tools/foundry`, but not added to the global Windows PATH.
- npm is not available in the current Windows PATH, so subgraph codegen/build were not re-run locally.
- Deployment JSON exists at `contracts/deployments/11155111.json`.
- Coverage and gas reports now contain real Foundry output.
- Slither still needs to be installed and run.
