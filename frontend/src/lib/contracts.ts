import { baseSepolia, hardhat, optimismSepolia, sepolia } from 'wagmi/chains'

export const supportedChains = [sepolia, baseSepolia, optimismSepolia, hardhat] as const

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
  {
    type: 'function',
    name: 'contribute',
    stateMutability: 'nonpayable',
    inputs: [{ name: 'amount', type: 'uint256' }],
    outputs: [],
  },
  {
    type: 'function',
    name: 'claimIPTokens',
    stateMutability: 'nonpayable',
    inputs: [],
    outputs: [{ name: 'amount', type: 'uint256' }],
  },
  {
    type: 'function',
    name: 'publish',
    stateMutability: 'nonpayable',
    inputs: [{ name: 'finalMetadataURI', type: 'string' }],
    outputs: [],
  },
  {
    type: 'function',
    name: 'buyAccess',
    stateMutability: 'nonpayable',
    inputs: [],
    outputs: [],
  },
  {
    type: 'function',
    name: 'enableTrading',
    stateMutability: 'nonpayable',
    inputs: [],
    outputs: [],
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
  {
    type: 'function',
    name: 'claim',
    stateMutability: 'nonpayable',
    inputs: [{ name: 'bookId', type: 'uint256' }],
    outputs: [{ name: 'amount', type: 'uint256' }],
  },
] as const

export const deployedContracts = {
  bookFactory: import.meta.env.VITE_BOOK_FACTORY_ADDRESS,
  revenueVault: import.meta.env.VITE_REVENUE_VAULT_ADDRESS,
  subgraphUrl: import.meta.env.VITE_SUBGRAPH_URL,
} as const
