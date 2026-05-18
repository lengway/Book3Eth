import { BookMarketAMM as BookMarketAMMTemplate } from '../generated/templates'
import { PoolCreated } from '../generated/BookMarketFactory/BookMarketFactory'
import { MarketPool } from '../generated/schema'

export function handlePoolCreated(event: PoolCreated): void {
  const entity = new MarketPool(event.params.pool.toHexString())

  entity.bookToken = event.params.bookToken
  entity.paymentToken = event.params.paymentToken
  entity.pool = event.params.pool
  entity.blockNumber = event.block.number
  entity.timestamp = event.block.timestamp

  entity.save()

  BookMarketAMMTemplate.create(event.params.pool)
}
