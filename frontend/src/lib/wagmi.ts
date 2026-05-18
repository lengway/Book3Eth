import { QueryClient } from '@tanstack/react-query'
import { createConfig, http } from 'wagmi'
import { baseSepolia, hardhat, optimismSepolia, sepolia } from 'wagmi/chains'
import { injected, metaMask } from 'wagmi/connectors'

export const queryClient = new QueryClient()

export const wagmiConfig = createConfig({
  chains: [sepolia, baseSepolia, optimismSepolia, hardhat],
  connectors: [injected(), metaMask()],
  transports: {
    [sepolia.id]: http(),
    [baseSepolia.id]: http(),
    [optimismSepolia.id]: http(),
    [hardhat.id]: http('http://127.0.0.1:8545'),
  },
})
