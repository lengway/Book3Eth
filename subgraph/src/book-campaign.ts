import { BigInt } from '@graphprotocol/graph-ts'
import { AccessPurchased, Contributed } from '../generated/templates/BookCampaign/BookCampaign'
import { AccessPurchase, CampaignContribution, CampaignLookup } from '../generated/schema'

function eventId(txHash: string, logIndex: BigInt): string {
  return txHash.concat('-').concat(logIndex.toString())
}

function bookIdForCampaign(campaign: string): BigInt {
  const lookup = CampaignLookup.load(campaign)
  if (lookup == null) {
    return BigInt.zero()
  }
  return lookup.bookId
}

export function handleContributed(event: Contributed): void {
  const entity = new CampaignContribution(eventId(event.transaction.hash.toHexString(), event.logIndex))

  entity.bookId = bookIdForCampaign(event.address.toHexString())
  entity.investor = event.params.investor
  entity.amount = event.params.amount
  entity.tokenAllocation = event.params.tokenAllocation
  entity.blockNumber = event.block.number
  entity.timestamp = event.block.timestamp

  entity.save()
}

export function handleAccessPurchased(event: AccessPurchased): void {
  const entity = new AccessPurchase(eventId(event.transaction.hash.toHexString(), event.logIndex))

  entity.bookId = bookIdForCampaign(event.address.toHexString())
  entity.reader = event.params.reader
  entity.amount = event.params.amount
  entity.blockNumber = event.block.number
  entity.timestamp = event.block.timestamp

  entity.save()
}
