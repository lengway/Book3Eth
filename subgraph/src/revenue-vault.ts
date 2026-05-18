import { RevenueClaimed } from '../generated/RevenueVault/RevenueVault'
import { RevenueClaim } from '../generated/schema'

export function handleRevenueClaimed(event: RevenueClaimed): void {
  const entity = new RevenueClaim(event.transaction.hash.toHexString().concat('-').concat(event.logIndex.toString()))

  entity.bookId = event.params.bookId
  entity.holder = event.params.holder
  entity.amount = event.params.amount
  entity.blockNumber = event.block.number
  entity.timestamp = event.block.timestamp

  entity.save()
}
