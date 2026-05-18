import { formatUnits, type Address } from 'viem'
import {
  addresses,
  ammAbi,
  bookCampaignAbi,
  bookFactoryAbi,
  erc20Abi,
  marketFactoryAbi,
  publicClient,
  readAccessNftAbi,
  revenueVaultAbi,
} from './contracts'

export const campaignStates = ['Funding', 'Funded', 'Published', 'Trading', 'Cancelled'] as const

export type BookRecord = {
  id: bigint
  campaign: Address
  ipToken: Address
  author: Address
  metadataURI: string
  tokenSymbol: string
  state: number
  raised: bigint
  fundingGoal: bigint
  fundingDeadline: bigint
  accessPrice: bigint
  pool: Address
  hasAccess?: boolean
  claimable?: bigint
}

export type PoolRecord = {
  pool: Address
  bookToken: Address
  bookSymbol: string
  reserveBook: bigint
  reservePayment: bigint
}

const zeroAddress = '0x0000000000000000000000000000000000000000' as Address

export function isZeroAddress(address: Address) {
  return address.toLowerCase() === zeroAddress
}

export function usdc(value: bigint) {
  return `${formatUnits(value, 6)} USDC`
}

export function tokenAmount(value: bigint) {
  return formatUnits(value, 18)
}

export function shortAddress(address: string) {
  return `${address.slice(0, 6)}...${address.slice(-4)}`
}

export async function loadBooks(account?: Address): Promise<BookRecord[]> {
  const nextBookId = await publicClient.readContract({
    address: addresses.bookFactory,
    abi: bookFactoryAbi,
    functionName: 'nextBookId',
  })

  const ids = Array.from({ length: Number(nextBookId - 1n) }, (_, index) => BigInt(index + 1))

  return Promise.all(
    ids.map(async (id) => {
      const [campaign, ipToken, author, metadataURI] = await publicClient.readContract({
        address: addresses.bookFactory,
        abi: bookFactoryAbi,
        functionName: 'books',
        args: [id],
      })

      const [state, raised, fundingGoal, fundingDeadline, accessPrice, tokenSymbol, pool] = await Promise.all([
        publicClient.readContract({ address: campaign, abi: bookCampaignAbi, functionName: 'state' }),
        publicClient.readContract({ address: campaign, abi: bookCampaignAbi, functionName: 'raised' }),
        publicClient.readContract({ address: campaign, abi: bookCampaignAbi, functionName: 'fundingGoal' }),
        publicClient.readContract({ address: campaign, abi: bookCampaignAbi, functionName: 'fundingDeadline' }),
        publicClient.readContract({ address: campaign, abi: bookCampaignAbi, functionName: 'accessPrice' }),
        publicClient.readContract({ address: ipToken, abi: erc20Abi, functionName: 'symbol' }),
        publicClient.readContract({
          address: addresses.marketFactory,
          abi: marketFactoryAbi,
          functionName: 'poolFor',
          args: [ipToken],
        }),
      ])

      const [hasAccess, claimable] = account
        ? await Promise.all([
            publicClient.readContract({
              address: addresses.readAccessNFT,
              abi: readAccessNftAbi,
              functionName: 'hasAccess',
              args: [id, account],
            }),
            publicClient.readContract({
              address: addresses.revenueVault,
              abi: revenueVaultAbi,
              functionName: 'claimable',
              args: [id, account],
            }),
          ])
        : [undefined, undefined]

      return {
        id,
        campaign,
        ipToken,
        author,
        metadataURI,
        tokenSymbol,
        state,
        raised,
        fundingGoal,
        fundingDeadline,
        accessPrice,
        pool,
        hasAccess,
        claimable,
      }
    }),
  )
}

export async function loadPools(): Promise<PoolRecord[]> {
  const length = await publicClient.readContract({
    address: addresses.marketFactory,
    abi: marketFactoryAbi,
    functionName: 'allPoolsLength',
  })

  const indexes = Array.from({ length: Number(length) }, (_, index) => BigInt(index))

  return Promise.all(
    indexes.map(async (index) => {
      const pool = await publicClient.readContract({
        address: addresses.marketFactory,
        abi: marketFactoryAbi,
        functionName: 'allPools',
        args: [index],
      })
      const [bookToken, reserveBook, reservePayment] = await Promise.all([
        publicClient.readContract({ address: pool, abi: ammAbi, functionName: 'bookToken' }),
        publicClient.readContract({ address: pool, abi: ammAbi, functionName: 'reserveBook' }),
        publicClient.readContract({ address: pool, abi: ammAbi, functionName: 'reservePayment' }),
      ])
      const bookSymbol = await publicClient.readContract({
        address: bookToken,
        abi: erc20Abi,
        functionName: 'symbol',
      })
      return { pool, bookToken, bookSymbol, reserveBook, reservePayment }
    }),
  )
}
