# Book3 Contracts

Ethereum/L2 smart contracts for Book3, a tokenized IP publishing dApp built around:

```text
fund -> read -> market
```

Authors create book funding campaigns, investors buy book-specific IP tokens, readers purchase non-transferable NFT access, and book revenue is distributed on-chain to IP token holders.

## Stack

- Foundry
- Solidity 0.8.24
- OpenZeppelin Contracts 5.6
- ERC20Votes + ERC20Permit
- ERC721 non-transferable access NFT
- ERC4626 protocol vault
- Governor + Timelock
- UUPS upgradeable registry
- Chainlink-style oracle adapter
- Constant-product AMM

## Commands

```shell
forge build
forge test -vv
forge fmt --check
forge coverage --ir-minimum --no-match-coverage "(script|test)"
```

Format files:

```shell
forge fmt
```

## Contracts

- `BookFactory` creates book campaigns and book IP tokens.
- `BookCampaign` manages funding, publishing, read access, author escrow, and market unlock.
- `BookIPToken` is a book-specific ERC20Votes/ERC20Permit token.
- `ReadAccessNFT` is a soulbound NFT access pass for reading.
- `RevenueVault` tracks reader revenue and token-holder claims.
- `BookMarketAMM` is a constant-product AMM with 0.3% fee and LP shares.
- `BookProtocolVault` is an ERC4626 vault used for the course vault requirement.
- `PriceOracleAdapter` wraps a Chainlink-style feed with stale-price checks.
- `BookGovernor` connects ERC20Votes governance to `TimelockController`.
- `BookRegistryV1` / `BookRegistryV2` demonstrate UUPS upgradeability.
- `RevenueMath` benchmarks Solidity vs inline Yul revenue-share math.

## Deploy

Create a `.env` from `.env.example`, then run:

```shell
forge script script/DeployBook3.s.sol:DeployBook3 \
  --rpc-url $RPC_URL \
  --broadcast \
  --verify
```

The script writes addresses to:

```text
deployments/<chain-id>.json
```

For local/demo deployment, `PAYMENT_TOKEN` and `CHAINLINK_FEED` may be omitted. The script will deploy mocks.

For L2 testnet deployment, set real addresses:

```shell
PAYMENT_TOKEN=0x...
CHAINLINK_FEED=0x...
TIMELOCK_DELAY=172800
VOTING_DELAY=86400
VOTING_PERIOD=604800
QUORUM_NUMERATOR=4
PROPOSAL_THRESHOLD=1000000000000000000
```

## Post-Deployment Verification

After deployment, export the deployed addresses and run:

```shell
forge script script/VerifyDeployment.s.sol:VerifyDeployment --rpc-url $RPC_URL
```

The verification script checks:

- factory dependencies exist,
- protocol vault is owned by the Timelock,
- registry upgrade authority is the Timelock,
- oracle feed is configured,
- governance token has supply,
- Governor points to the Timelock,
- Governor has proposer and canceller roles.

## Current Test Suite

```text
Run `forge test -vv` to verify the current suite.
```

Covered flows:

- campaign creation,
- funding success,
- funding refunds,
- IP token claim,
- read access NFT minting,
- soulbound access restriction,
- revenue claim,
- 7-day trading unlock,
- ERC4626 deposit/withdraw/pause,
- oracle stale/incomplete/invalid price checks,
- AMM liquidity/swap/slippage,
- Governor propose/vote/queue/execute,
- UUPS V1 -> V2 upgrade,
- Yul vs Solidity revenue math.
