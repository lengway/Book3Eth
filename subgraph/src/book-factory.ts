import { BookCreated } from '../generated/BookFactory/BookFactory'
import { BookCampaign as BookCampaignTemplate } from '../generated/templates'
import { Book, CampaignLookup } from '../generated/schema'

export function handleBookCreated(event: BookCreated): void {
  const entity = new Book(event.params.bookId.toString())

  entity.bookId = event.params.bookId
  entity.author = event.params.author
  entity.campaign = event.params.campaign
  entity.ipToken = event.params.ipToken
  entity.metadataURI = event.params.metadataURI
  entity.createdAtBlock = event.block.number
  entity.createdAtTimestamp = event.block.timestamp

  entity.save()

  const lookup = new CampaignLookup(event.params.campaign.toHexString())
  lookup.bookId = event.params.bookId
  lookup.save()

  BookCampaignTemplate.create(event.params.campaign)
}
