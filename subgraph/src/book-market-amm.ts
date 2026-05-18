import { Swapped } from '../generated/templates/BookMarketAMM/BookMarketAMM'
import { MarketSwap } from '../generated/schema'

export function handleSwapped(event: Swapped): void {
  const entity = new MarketSwap(event.transaction.hash.toHexString().concat('-').concat(event.logIndex.toString()))

  entity.pool = event.address
  entity.trader = event.params.trader
  entity.tokenIn = event.params.tokenIn
  entity.tokenOut = event.params.tokenOut
  entity.amountIn = event.params.amountIn
  entity.amountOut = event.params.amountOut
  entity.blockNumber = event.block.number
  entity.timestamp = event.block.timestamp

  entity.save()
}
