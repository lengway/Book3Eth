export type Campaign = {
  id: number
  title: string
  author: string
  genre: string
  stage: 'Funding' | 'Published' | 'Trading'
  raised: number
  goal: number
  tokenSymbol: string
  accessPrice: number
  marketPrice: number
  summary: string
}

export const campaigns: Campaign[] = [
  {
    id: 1,
    title: 'The Last Archive',
    author: 'Mira Stone',
    genre: 'Speculative fiction',
    stage: 'Funding',
    raised: 720,
    goal: 1000,
    tokenSymbol: 'ARCHIVE',
    accessPrice: 25,
    marketPrice: 1.18,
    summary: 'A scholar funds a forbidden library that remembers futures instead of history.',
  },
  {
    id: 2,
    title: 'Signal Beneath Snow',
    author: 'Ren Vale',
    genre: 'Mystery',
    stage: 'Published',
    raised: 1000,
    goal: 1000,
    tokenSymbol: 'SNOW',
    accessPrice: 18,
    marketPrice: 0.94,
    summary: 'A cold-case thriller where every reader purchase flows back to IP holders.',
  },
  {
    id: 3,
    title: 'Copper Saints',
    author: 'Ayla Morgen',
    genre: 'Fantasy',
    stage: 'Trading',
    raised: 1500,
    goal: 1500,
    tokenSymbol: 'SAINT',
    accessPrice: 30,
    marketPrice: 1.42,
    summary: 'An industrial fantasy series with an unlocked secondary market for early patrons.',
  },
]

export const projectMilestones = [
  { label: 'Contracts MVP', value: 78 },
  { label: 'Frontend MVP', value: 45 },
  { label: 'Docs & reports', value: 38 },
  { label: 'Deploy readiness', value: 30 },
]
