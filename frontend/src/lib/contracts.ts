import { createPublicClient, http, type Address } from 'viem'
import { sepolia } from 'wagmi/chains'

export const chain = sepolia

export const publicClient = createPublicClient({
  chain,
  transport: http(),
})

export const addresses = {
  bookFactory: '0x33f1E3b07A6FbCdb77585296E280406E80d755Bc',
  readAccessNFT: '0x54163EA0cE1AB9434720d469Cec1eD77BC0db5be',
  revenueVault: '0xEC6969E56fe722367D5AF98E12e29Cd4eC8a4453',
  marketFactory: '0xEf27b57Fc6E2B144Ec60cC7F3491f3a67d62446B',
  paymentToken: '0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238',
  governor: '0xc35dE62C1147E2799E037a423D5fb4680394C495',
  timelock: '0xFE925eDcCE954742a0c8564A3F85211F0EBa855C',
} as const satisfies Record<string, Address>

export const bookFactoryAbi = [
  {
    type: 'function',
    name: 'createBook',
    stateMutability: 'nonpayable',
    inputs: [
      { name: 'tokenName', type: 'string' },
      { name: 'tokenSymbol', type: 'string' },
      { name: 'metadataURI', type: 'string' },
      { name: 'fundingGoal', type: 'uint256' },
      { name: 'ipTokenSupply', type: 'uint256' },
      { name: 'fundingDuration', type: 'uint256' },
      { name: 'accessPrice', type: 'uint256' },
    ],
    outputs: [
      { name: 'bookId', type: 'uint256' },
      { name: 'campaign', type: 'address' },
      { name: 'ipToken', type: 'address' },
    ],
  },
  {
    type: 'function',
    name: 'nextBookId',
    stateMutability: 'view',
    inputs: [],
    outputs: [{ type: 'uint256' }],
  },
  {
    type: 'function',
    name: 'books',
    stateMutability: 'view',
    inputs: [{ name: 'bookId', type: 'uint256' }],
    outputs: [
      { name: 'campaign', type: 'address' },
      { name: 'ipToken', type: 'address' },
      { name: 'author', type: 'address' },
      { name: 'metadataURI', type: 'string' },
    ],
  },
  {
    type: 'event',
    name: 'BookCreated',
    inputs: [
      { indexed: true, name: 'bookId', type: 'uint256' },
      { indexed: true, name: 'author', type: 'address' },
      { indexed: true, name: 'campaign', type: 'address' },
      { indexed: false, name: 'ipToken', type: 'address' },
      { indexed: false, name: 'metadataURI', type: 'string' },
    ],
  },
] as const

export const bookCampaignAbi = [
  { type: 'function', name: 'bookId', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'author', stateMutability: 'view', inputs: [], outputs: [{ type: 'address' }] },
  { type: 'function', name: 'fundingGoal', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'raised', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'fundingDeadline', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'accessPrice', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'metadataURI', stateMutability: 'view', inputs: [], outputs: [{ type: 'string' }] },
  { type: 'function', name: 'state', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint8' }] },
  { type: 'function', name: 'contribute', stateMutability: 'nonpayable', inputs: [{ name: 'amount', type: 'uint256' }], outputs: [] },
  { type: 'function', name: 'claimIPTokens', stateMutability: 'nonpayable', inputs: [], outputs: [{ name: 'amount', type: 'uint256' }] },
  { type: 'function', name: 'publish', stateMutability: 'nonpayable', inputs: [{ name: 'finalMetadataURI', type: 'string' }], outputs: [] },
  { type: 'function', name: 'buyAccess', stateMutability: 'nonpayable', inputs: [], outputs: [] },
  { type: 'function', name: 'enableTrading', stateMutability: 'nonpayable', inputs: [], outputs: [] },
] as const

export const erc20Abi = [
  { type: 'function', name: 'approve', stateMutability: 'nonpayable', inputs: [{ name: 'spender', type: 'address' }, { name: 'amount', type: 'uint256' }], outputs: [{ type: 'bool' }] },
  { type: 'function', name: 'balanceOf', stateMutability: 'view', inputs: [{ name: 'account', type: 'address' }], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'symbol', stateMutability: 'view', inputs: [], outputs: [{ type: 'string' }] },
  { type: 'function', name: 'decimals', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint8' }] },
] as const

export const readAccessNftAbi = [
  {
    type: 'function',
    name: 'hasAccess',
    stateMutability: 'view',
    inputs: [
      { name: 'bookId', type: 'uint256' },
      { name: 'reader', type: 'address' },
    ],
    outputs: [{ type: 'bool' }],
  },
] as const

export const revenueVaultAbi = [
  {
    type: 'function',
    name: 'claimable',
    stateMutability: 'view',
    inputs: [
      { name: 'bookId', type: 'uint256' },
      { name: 'holder', type: 'address' },
    ],
    outputs: [{ type: 'uint256' }],
  },
  { type: 'function', name: 'claim', stateMutability: 'nonpayable', inputs: [{ name: 'bookId', type: 'uint256' }], outputs: [{ name: 'amount', type: 'uint256' }] },
] as const

export const marketFactoryAbi = [
  { type: 'function', name: 'allPoolsLength', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'allPools', stateMutability: 'view', inputs: [{ name: 'index', type: 'uint256' }], outputs: [{ type: 'address' }] },
  { type: 'function', name: 'poolFor', stateMutability: 'view', inputs: [{ name: 'bookToken', type: 'address' }], outputs: [{ type: 'address' }] },
  {
    type: 'function',
    name: 'createPool',
    stateMutability: 'nonpayable',
    inputs: [
      { name: 'bookToken', type: 'address' },
      { name: 'lpName', type: 'string' },
      { name: 'lpSymbol', type: 'string' },
    ],
    outputs: [{ name: 'pool', type: 'address' }],
  },
] as const

export const ammAbi = [
  { type: 'function', name: 'bookToken', stateMutability: 'view', inputs: [], outputs: [{ type: 'address' }] },
  { type: 'function', name: 'paymentToken', stateMutability: 'view', inputs: [], outputs: [{ type: 'address' }] },
  { type: 'function', name: 'reserveBook', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  { type: 'function', name: 'reservePayment', stateMutability: 'view', inputs: [], outputs: [{ type: 'uint256' }] },
  {
    type: 'function',
    name: 'addLiquidity',
    stateMutability: 'nonpayable',
    inputs: [
      { name: 'bookAmount', type: 'uint256' },
      { name: 'paymentAmount', type: 'uint256' },
      { name: 'minLiquidity', type: 'uint256' },
    ],
    outputs: [{ name: 'liquidity', type: 'uint256' }],
  },
  {
    type: 'function',
    name: 'swapExactPaymentForBook',
    stateMutability: 'nonpayable',
    inputs: [
      { name: 'paymentAmountIn', type: 'uint256' },
      { name: 'minBookOut', type: 'uint256' },
    ],
    outputs: [{ name: 'bookOut', type: 'uint256' }],
  },
] as const
