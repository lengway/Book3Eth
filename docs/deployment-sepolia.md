# Book3 Sepolia Deployment

Network: Ethereum Sepolia

Chain ID: `11155111`

Date: 2026-05-18

Status:

- Contracts deployed.
- Post-deployment verification script passed.
- All 12 deployed contracts verified on Etherscan.

Deployment artifact:

- `contracts/deployments/11155111.json`

Core addresses:

| Contract | Address |
| --- | --- |
| BookFactory | `0x33f1E3b07A6FbCdb77585296E280406E80d755Bc` |
| ReadAccessNFT | `0x54163EA0cE1AB9434720d469Cec1eD77BC0db5be` |
| RevenueVault | `0xEC6969E56fe722367D5AF98E12e29Cd4eC8a4453` |
| BookProtocolVault | `0x5118C25013dDa895197DB99ce77C53Fa0BF8Cf60` |
| PriceOracleAdapter | `0x0520a0DB5E8429f7C445ad16800A7a1918f68194` |
| RevenueMath | `0x82eaA9AAb643682Ec12A3aCF5922553F4DcD8D51` |
| BookMarketFactory | `0xEf27b57Fc6E2B144Ec60cC7F3491f3a67d62446B` |
| BookRegistryV1 Implementation | `0x9ECcAc7CAD562550660fD1B4147E84f004E410B7` |
| BookRegistry Proxy | `0x5875b97e91E19E3b3927ad11F5B09C4DDcc41610` |
| Governance Token | `0x33e3486eA052A66e1961750Fd266DB77d3E221BF` |
| TimelockController | `0xFE925eDcCE954742a0c8564A3F85211F0EBa855C` |
| BookGovernor | `0xc35dE62C1147E2799E037a423D5fb4680394C495` |

External dependencies:

| Dependency | Address |
| --- | --- |
| Sepolia USDC | `0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238` |
| Chainlink ETH/USD Feed | `0x694AA1769357215DE4FAC081bf1f309aDC325306` |

Verification command:

```shell
forge script script/VerifyDeployment.s.sol:VerifyDeployment --rpc-url $RPC_URL
```

Verification result:

```text
Deployment verification passed.
Factory: 0x33f1E3b07A6FbCdb77585296E280406E80d755Bc
Governor: 0xc35dE62C1147E2799E037a423D5fb4680394C495
Timelock: 0xFE925eDcCE954742a0c8564A3F85211F0EBa855C
```
