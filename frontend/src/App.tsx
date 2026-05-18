import { useMemo, useState, type FormEvent } from 'react'
import { Link, NavLink, Route, Routes, useParams } from 'react-router-dom'
import { parseUnits, type Address } from 'viem'
import { useAccount, useConnect, useDisconnect, useSwitchChain, useWriteContract } from 'wagmi'
import { sepolia } from 'wagmi/chains'
import {
  ArrowRight,
  BookOpen,
  CandlestickChart,
  CircleDollarSign,
  Library,
  PenLine,
  RefreshCw,
  Wallet,
} from 'lucide-react'
import SplitText from './components/SplitText'
import { Badge } from './components/ui/badge'
import { Button } from './components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from './components/ui/card'
import { Input } from './components/ui/input'
import { Label } from './components/ui/label'
import { Progress } from './components/ui/progress'
import { Separator } from './components/ui/separator'
import { Textarea } from './components/ui/textarea'
import { useBook3Data } from './hooks/useBook3Data'
import {
  campaignStates,
  isZeroAddress,
  shortAddress,
  usdc,
  type BookRecord,
} from './lib/book3'
import {
  addresses,
  ammAbi,
  bookCampaignAbi,
  bookFactoryAbi,
  erc20Abi,
  marketFactoryAbi,
  revenueVaultAbi,
} from './lib/contracts'
import './App.css'

function App() {
  const account = useAccount()
  const data = useBook3Data(account.address)

  return (
    <main className="min-h-screen bg-background">
      <AppShell account={account} onRefresh={data.refresh} />
      <Routes>
        <Route path="/" element={<Home books={data.books} poolsCount={data.pools.length} />} />
        <Route path="/fund" element={<Fund books={data.books} loading={data.loading} error={data.error} refresh={data.refresh} />} />
        <Route path="/fund/:bookId" element={<BookDetail books={data.books} refresh={data.refresh} />} />
        <Route path="/read" element={<Read books={data.books} refresh={data.refresh} />} />
        <Route path="/market" element={<Market books={data.books} refresh={data.refresh} />} />
        <Route path="/portfolio" element={<Portfolio books={data.books} refresh={data.refresh} />} />
      </Routes>
    </main>
  )
}

function AppShell({
  account,
  onRefresh,
}: {
  account: ReturnType<typeof useAccount>
  onRefresh: () => void
}) {
  const { connect, connectors, isPending } = useConnect()
  const { disconnect } = useDisconnect()
  const { switchChain } = useSwitchChain()
  const [walletError, setWalletError] = useState<string | null>(null)
  const metaMaskConnector = connectors.find((connector) => connector.id === 'metaMask') ?? connectors[0]
  const wrongNetwork = account.isConnected && account.chainId !== sepolia.id

  function connectWallet() {
    setWalletError(null)
    connect(
      { connector: metaMaskConnector, chainId: sepolia.id },
      {
        onError(error) {
          setWalletError(error.message || 'MetaMask connection failed. Unlock MetaMask and try again.')
        },
      },
    )
  }

  return (
    <header className="sticky top-0 z-30 border-b bg-background/90 backdrop-blur">
      <div className="mx-auto flex max-w-7xl items-center justify-between px-4 py-3 sm:px-6 lg:px-8">
        <Link to="/" className="flex items-center gap-3">
          <div className="grid size-9 place-items-center rounded-lg bg-primary text-primary-foreground">
            <BookOpen className="size-5" />
          </div>
          <div>
            <p className="text-sm font-semibold leading-none">Book3</p>
            <p className="text-xs text-muted-foreground">Sepolia dApp</p>
          </div>
        </Link>
        <nav className="hidden items-center gap-2 md:flex">
          <NavItem to="/fund">Fund</NavItem>
          <NavItem to="/read">Read</NavItem>
          <NavItem to="/market">Market</NavItem>
          <NavItem to="/portfolio">Portfolio</NavItem>
        </nav>
        <div className="flex items-center gap-2">
          <Button variant="outline" size="icon" onClick={onRefresh} title="Refresh on-chain data">
            <RefreshCw className="size-4" />
          </Button>
          {wrongNetwork && (
            <Button variant="destructive" onClick={() => switchChain({ chainId: sepolia.id })}>
              Switch Sepolia
            </Button>
          )}
          <Button
            type="button"
            variant={account.isConnected ? 'outline' : 'default'}
            onClick={() => (account.isConnected ? disconnect() : connectWallet())}
            disabled={!metaMaskConnector || isPending}
          >
            <Wallet className="size-4" />
            {account.address ? shortAddress(account.address) : 'Connect'}
          </Button>
        </div>
      </div>
      {walletError && (
        <div className="border-t bg-destructive/10 px-4 py-2 text-center text-sm text-destructive">
          {walletError}
        </div>
      )}
    </header>
  )
}

function NavItem({ to, children }: { to: string; children: string }) {
  return (
    <NavLink
      to={to}
      className={({ isActive }) =>
        `rounded-lg px-3 py-2 text-sm transition ${
          isActive ? 'bg-primary text-primary-foreground' : 'text-muted-foreground hover:bg-muted hover:text-foreground'
        }`
      }
    >
      {children}
    </NavLink>
  )
}

function Home({ books, poolsCount }: { books: BookRecord[]; poolsCount: number }) {
  return (
    <section className="mx-auto grid max-w-7xl gap-8 px-4 py-10 sm:px-6 lg:grid-cols-[1.1fr_0.9fr] lg:px-8 lg:py-16">
      <div className="flex flex-col justify-center gap-6">
        <Badge className="w-fit" variant="secondary">Live Sepolia deployment</Badge>
        <SplitText
          text="Fund books, sell read access, and trade IP tokens."
          tag="h1"
          splitType="words"
          textAlign="left"
          className="max-w-3xl text-left text-4xl font-semibold tracking-tight sm:text-6xl"
        />
        <p className="max-w-2xl text-lg text-muted-foreground">
          This is the live Book3 dApp surface. Campaigns, read access, revenue claims, and
          market pools are loaded from deployed Sepolia contracts.
        </p>
        <div className="flex flex-wrap gap-3">
          <Button asChild size="lg">
            <Link to="/fund">
              Start in Fund
              <ArrowRight className="size-4" />
            </Link>
          </Button>
          <Button asChild size="lg" variant="outline">
            <Link to="/market">Open Market</Link>
          </Button>
        </div>
      </div>
      <Card>
        <CardHeader>
          <CardTitle>Protocol Status</CardTitle>
          <CardDescription>No seeded data. These counts come from contract reads.</CardDescription>
        </CardHeader>
        <CardContent className="grid gap-3">
          <StatusRow icon={PenLine} label="Books created" value={books.length.toString()} />
          <StatusRow icon={Library} label="Readable books" value={books.filter((book) => book.state >= 2 && book.state <= 3).length.toString()} />
          <StatusRow icon={CandlestickChart} label="Market pools" value={poolsCount.toString()} />
          <StatusRow icon={CircleDollarSign} label="Payment asset" value="Sepolia USDC" />
          <Separator />
          <AddressRow label="BookFactory" value={addresses.bookFactory} />
          <AddressRow label="MarketFactory" value={addresses.marketFactory} />
          <AddressRow label="RevenueVault" value={addresses.revenueVault} />
        </CardContent>
      </Card>
    </section>
  )
}

function Fund({
  books,
  loading,
  error,
  refresh,
}: {
  books: BookRecord[]
  loading: boolean
  error: string | null
  refresh: () => void
}) {
  return (
    <Page title="Fund" description="Authors create campaigns. Investors fund them with Sepolia USDC and claim book IP tokens.">
      <CreateCampaign refresh={refresh} />
      {loading && <Card><CardContent className="p-6 text-muted-foreground">Loading on-chain campaigns...</CardContent></Card>}
      {error && <Card><CardContent className="p-6 text-destructive">{error}</CardContent></Card>}
      {!loading && books.length === 0 && (
        <EmptyState title="No campaigns yet" description="Create the first Book3 campaign from the form above. It will be written to BookFactory on Sepolia." />
      )}
      <div className="grid gap-4 lg:grid-cols-3">
        {books.map((book) => <BookCard key={book.id.toString()} book={book} />)}
      </div>
    </Page>
  )
}

function Read({ books, refresh }: { books: BookRecord[]; refresh: () => void }) {
  const readable = books.filter((book) => book.state === 2 || book.state === 3)
  return (
    <Page title="Read" description="Published books become readable through soulbound access NFTs.">
      {readable.length === 0 && <EmptyState title="No published books yet" description="Fund and publish a campaign first, then the book will appear here." />}
      <div className="grid gap-4 lg:grid-cols-3">
        {readable.map((book) => (
          <Card key={book.id.toString()}>
            <CardHeader>
              <Badge className="w-fit">{book.hasAccess ? 'Access owned' : 'Access required'}</Badge>
              <CardTitle>Book #{book.id.toString()}</CardTitle>
              <CardDescription className="break-all">{book.metadataURI}</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <Info label="Access price" value={usdc(book.accessPrice)} />
              <Info label="Campaign" value={shortAddress(book.campaign)} />
              <BuyAccess book={book} refresh={refresh} />
            </CardContent>
          </Card>
        ))}
      </div>
    </Page>
  )
}

function Market({ books, refresh }: { books: BookRecord[]; refresh: () => void }) {
  return (
    <Page title="Market" description="Create AMM pools for book IP tokens, then add liquidity and swap. Empty market state is real, not mocked.">
      {books.length === 0 && <EmptyState title="No books for market creation" description="Create and fund a book first. Market pools are created per book IP token." />}
      <div className="grid gap-4 lg:grid-cols-2">
        {books.map((book) => (
          <MarketPanel key={book.id.toString()} book={book} refresh={refresh} />
        ))}
      </div>
    </Page>
  )
}

function Portfolio({ books, refresh }: { books: BookRecord[]; refresh: () => void }) {
  return (
    <Page title="Portfolio" description="Wallet-specific access and revenue claim state from deployed contracts.">
      {books.length === 0 && <EmptyState title="No portfolio positions" description="Fund a campaign, claim IP tokens, or buy access to populate this screen." />}
      <div className="grid gap-4 lg:grid-cols-2">
        {books.map((book) => (
          <Card key={book.id.toString()}>
            <CardHeader>
              <CardTitle>Book #{book.id.toString()}</CardTitle>
              <CardDescription>{book.tokenSymbol}</CardDescription>
            </CardHeader>
            <CardContent className="space-y-3">
              <Info label="Read access" value={book.hasAccess ? 'Owned' : 'Not owned'} />
              <Info label="Claimable revenue" value={book.claimable === undefined ? 'Connect wallet' : usdc(book.claimable)} />
              <ClaimRevenue book={book} refresh={refresh} />
            </CardContent>
          </Card>
        ))}
      </div>
    </Page>
  )
}

function BookDetail({ books, refresh }: { books: BookRecord[]; refresh: () => void }) {
  const params = useParams()
  const book = books.find((item) => item.id.toString() === params.bookId)

  if (!book) {
    return <Page title="Campaign" description="Loading campaign from deployed BookFactory..."><EmptyState title="Book not found yet" description="Refresh after the creation transaction is mined." /></Page>
  }

  return (
    <Page title={`Book #${book.id.toString()}`} description="Full campaign controls for author, investor, reader, and market maker flows.">
      <div className="grid gap-4 lg:grid-cols-[1fr_0.8fr]">
        <Card>
          <CardHeader>
            <Badge className="w-fit">{campaignStates[book.state] ?? 'Unknown'}</Badge>
            <CardTitle>{book.tokenSymbol} campaign</CardTitle>
            <CardDescription className="break-all">{book.metadataURI}</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            <div>
              <div className="mb-2 flex justify-between text-sm">
                <span>{usdc(book.raised)} raised</span>
                <span className="text-muted-foreground">{usdc(book.fundingGoal)} goal</span>
              </div>
              <Progress value={Number((book.raised * 100n) / book.fundingGoal)} />
            </div>
            <div className="grid gap-3 md:grid-cols-2">
              <Info label="Author" value={shortAddress(book.author)} />
              <Info label="Campaign" value={shortAddress(book.campaign)} />
              <Info label="IP token" value={shortAddress(book.ipToken)} />
              <Info label="Access price" value={usdc(book.accessPrice)} />
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader>
            <CardTitle>Actions</CardTitle>
            <CardDescription>Every button sends a real Sepolia transaction.</CardDescription>
          </CardHeader>
          <CardContent className="space-y-5">
            <Contribute book={book} refresh={refresh} />
            <ClaimIpTokens book={book} refresh={refresh} />
            <PublishBook book={book} refresh={refresh} />
            <BuyAccess book={book} refresh={refresh} />
            <CreatePool book={book} refresh={refresh} />
          </CardContent>
        </Card>
      </div>
    </Page>
  )
}

function CreateCampaign({ refresh }: { refresh: () => void }) {
  const { writeContract, isPending } = useWriteContract()
  const [form, setForm] = useState({
    title: '',
    symbol: '',
    metadataURI: '',
    goal: '10',
    supply: '1000',
    durationDays: '14',
    accessPrice: '1',
  })

  function submit(event: FormEvent) {
    event.preventDefault()
    writeContract(
      {
        address: addresses.bookFactory,
        abi: bookFactoryAbi,
        functionName: 'createBook',
        args: [
          `${form.title} IP`,
          form.symbol,
          form.metadataURI,
          parseUnits(form.goal, 6),
          parseUnits(form.supply, 18),
          BigInt(Number(form.durationDays) * 24 * 60 * 60),
          parseUnits(form.accessPrice, 6),
        ],
      },
      { onSuccess: refresh },
    )
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle>Create a funding campaign</CardTitle>
        <CardDescription>Writes directly to the deployed BookFactory on Sepolia.</CardDescription>
      </CardHeader>
      <CardContent>
        <form onSubmit={submit} className="grid gap-4 md:grid-cols-3">
          <Field label="Book title" value={form.title} onChange={(value) => setForm({ ...form, title: value })} placeholder="The Last Archive" />
          <Field label="Token symbol" value={form.symbol} onChange={(value) => setForm({ ...form, symbol: value })} placeholder="ARCHIVE" />
          <Field label="Goal, USDC" value={form.goal} onChange={(value) => setForm({ ...form, goal: value })} />
          <Field label="IP supply" value={form.supply} onChange={(value) => setForm({ ...form, supply: value })} />
          <Field label="Duration, days" value={form.durationDays} onChange={(value) => setForm({ ...form, durationDays: value })} />
          <Field label="Access price, USDC" value={form.accessPrice} onChange={(value) => setForm({ ...form, accessPrice: value })} />
          <div className="md:col-span-3">
            <Label>Metadata URI</Label>
            <Textarea value={form.metadataURI} onChange={(event) => setForm({ ...form, metadataURI: event.target.value })} placeholder="ipfs://..." required />
          </div>
          <Button className="w-fit" disabled={isPending}>{isPending ? 'Sending...' : 'Create campaign'}</Button>
        </form>
      </CardContent>
    </Card>
  )
}

function Contribute({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const [amount, setAmount] = useState('1')
  return <DualStep amount={amount} setAmount={setAmount} spender={book.campaign} target={book.campaign} label="Contribute USDC" functionName="contribute" refresh={refresh} />
}

function BuyAccess({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const { writeContract, isPending } = useWriteContract()
  return (
    <div className="space-y-2">
      <Label>Read access</Label>
      <div className="flex gap-2">
        <Button variant="outline" onClick={() => writeContract({ address: addresses.paymentToken, abi: erc20Abi, functionName: 'approve', args: [book.campaign, book.accessPrice] })}>Approve {usdc(book.accessPrice)}</Button>
        <Button disabled={isPending || book.hasAccess} onClick={() => writeContract({ address: book.campaign, abi: bookCampaignAbi, functionName: 'buyAccess' }, { onSuccess: refresh })}>
          {book.hasAccess ? 'Owned' : 'Buy access'}
        </Button>
      </div>
    </div>
  )
}

function ClaimIpTokens({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const { writeContract, isPending } = useWriteContract()
  return <Button variant="outline" disabled={isPending} onClick={() => writeContract({ address: book.campaign, abi: bookCampaignAbi, functionName: 'claimIPTokens' }, { onSuccess: refresh })}>Claim IP tokens</Button>
}

function PublishBook({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const [uri, setUri] = useState(book.metadataURI)
  const { writeContract, isPending } = useWriteContract()
  return (
    <div className="space-y-2">
      <Label>Publish final metadata</Label>
      <div className="flex gap-2">
        <Input value={uri} onChange={(event) => setUri(event.target.value)} />
        <Button disabled={isPending} onClick={() => writeContract({ address: book.campaign, abi: bookCampaignAbi, functionName: 'publish', args: [uri] }, { onSuccess: refresh })}>Publish</Button>
      </div>
    </div>
  )
}

function CreatePool({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const { writeContract, isPending } = useWriteContract()
  if (!isZeroAddress(book.pool)) return <Info label="Market pool" value={shortAddress(book.pool)} />
  const tradingReady = book.state === 3
  return (
    <div className="space-y-2">
      {!tradingReady && <p className="text-sm text-muted-foreground">Pool opens after the campaign reaches Trading state.</p>}
      <Button
        disabled={isPending || !tradingReady}
        onClick={() =>
          writeContract(
            {
              address: addresses.marketFactory,
              abi: marketFactoryAbi,
              functionName: 'createPool',
              args: [book.ipToken, `${book.tokenSymbol} LP`, `${book.tokenSymbol}-LP`],
            },
            { onSuccess: refresh },
          )
        }
      >
        Create AMM pool
      </Button>
    </div>
  )
}

function ClaimRevenue({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const { writeContract, isPending } = useWriteContract()
  return (
    <Button
      disabled={isPending || !book.claimable}
      onClick={() => writeContract({ address: addresses.revenueVault, abi: revenueVaultAbi, functionName: 'claim', args: [book.id] }, { onSuccess: refresh })}
    >
      Claim revenue
    </Button>
  )
}

function MarketPanel({ book, refresh }: { book: BookRecord; refresh: () => void }) {
  const [bookAmount, setBookAmount] = useState('10')
  const [paymentAmount, setPaymentAmount] = useState('10')
  const [swapAmount, setSwapAmount] = useState('1')
  const { writeContract, isPending } = useWriteContract()

  const hasPool = !isZeroAddress(book.pool)

  return (
    <Card>
      <CardHeader>
        <Badge className="w-fit">{hasPool ? 'Pool live' : 'No pool yet'}</Badge>
        <CardTitle>Book #{book.id.toString()} / {book.tokenSymbol}</CardTitle>
        <CardDescription>Campaign state: {campaignStates[book.state]}</CardDescription>
      </CardHeader>
      <CardContent className="space-y-4">
        <CreatePool book={book} refresh={refresh} />
        {hasPool && (
          <>
            <div className="grid gap-3 md:grid-cols-2">
              <Field label="Book token amount" value={bookAmount} onChange={setBookAmount} />
              <Field label="USDC amount" value={paymentAmount} onChange={setPaymentAmount} />
            </div>
            <div className="flex flex-wrap gap-2">
              <Button variant="outline" onClick={() => writeContract({ address: book.ipToken, abi: erc20Abi, functionName: 'approve', args: [book.pool, parseUnits(bookAmount, 18)] })}>Approve IP</Button>
              <Button variant="outline" onClick={() => writeContract({ address: addresses.paymentToken, abi: erc20Abi, functionName: 'approve', args: [book.pool, parseUnits(paymentAmount, 6)] })}>Approve USDC</Button>
              <Button
                disabled={isPending}
                onClick={() =>
                  writeContract(
                    {
                      address: book.pool,
                      abi: ammAbi,
                      functionName: 'addLiquidity',
                      args: [parseUnits(bookAmount, 18), parseUnits(paymentAmount, 6), 1n],
                    },
                    { onSuccess: refresh },
                  )
                }
              >
                Add liquidity
              </Button>
            </div>
            <Separator />
            <Field label="Swap USDC for IP token" value={swapAmount} onChange={setSwapAmount} />
            <div className="flex flex-wrap gap-2">
              <Button variant="outline" onClick={() => writeContract({ address: addresses.paymentToken, abi: erc20Abi, functionName: 'approve', args: [book.pool, parseUnits(swapAmount, 6)] })}>Approve swap</Button>
              <Button
                disabled={isPending}
                onClick={() =>
                  writeContract(
                    {
                      address: book.pool,
                      abi: ammAbi,
                      functionName: 'swapExactPaymentForBook',
                      args: [parseUnits(swapAmount, 6), 1n],
                    },
                    { onSuccess: refresh },
                  )
                }
              >
                Swap
              </Button>
            </div>
          </>
        )}
      </CardContent>
    </Card>
  )
}

function DualStep({
  amount,
  setAmount,
  spender,
  target,
  label,
  functionName,
  refresh,
}: {
  amount: string
  setAmount: (value: string) => void
  spender: Address
  target: Address
  label: string
  functionName: 'contribute'
  refresh: () => void
}) {
  const { writeContract, isPending } = useWriteContract()
  const parsed = useMemo(() => parseUnits(amount || '0', 6), [amount])
  return (
    <div className="space-y-2">
      <Field label={label} value={amount} onChange={setAmount} />
      <div className="flex gap-2">
        <Button variant="outline" onClick={() => writeContract({ address: addresses.paymentToken, abi: erc20Abi, functionName: 'approve', args: [spender, parsed] })}>Approve</Button>
        <Button disabled={isPending} onClick={() => writeContract({ address: target, abi: bookCampaignAbi, functionName, args: [parsed] }, { onSuccess: refresh })}>Submit</Button>
      </div>
    </div>
  )
}

function BookCard({ book }: { book: BookRecord }) {
  return (
    <Card>
      <CardHeader>
        <div className="flex items-center justify-between gap-2">
          <Badge variant="secondary">{campaignStates[book.state]}</Badge>
          <span className="text-sm text-muted-foreground">{book.tokenSymbol}</span>
        </div>
        <CardTitle>Book #{book.id.toString()}</CardTitle>
        <CardDescription className="break-all">{book.metadataURI}</CardDescription>
      </CardHeader>
      <CardContent className="space-y-4">
        <div>
          <div className="mb-2 flex justify-between text-sm">
            <span>{usdc(book.raised)}</span>
            <span className="text-muted-foreground">{usdc(book.fundingGoal)}</span>
          </div>
          <Progress value={Number((book.raised * 100n) / book.fundingGoal)} />
        </div>
        <Button asChild className="w-full">
          <Link to={`/fund/${book.id.toString()}`}>Open campaign</Link>
        </Button>
      </CardContent>
    </Card>
  )
}

function Page({ title, description, children }: { title: string; description: string; children: React.ReactNode }) {
  return (
    <section className="mx-auto max-w-7xl space-y-6 px-4 py-8 sm:px-6 lg:px-8">
      <div>
        <h1 className="text-3xl font-semibold tracking-tight">{title}</h1>
        <p className="mt-2 max-w-3xl text-muted-foreground">{description}</p>
      </div>
      {children}
    </section>
  )
}

function Field({ label, value, onChange, placeholder }: { label: string; value: string; onChange: (value: string) => void; placeholder?: string }) {
  return (
    <div className="space-y-2">
      <Label>{label}</Label>
      <Input value={value} onChange={(event) => onChange(event.target.value)} placeholder={placeholder} required />
    </div>
  )
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-lg border p-3">
      <p className="text-sm text-muted-foreground">{label}</p>
      <p className="break-all font-medium">{value}</p>
    </div>
  )
}

function StatusRow({ icon: Icon, label, value }: { icon: typeof BookOpen; label: string; value: string }) {
  return (
    <div className="flex items-center justify-between rounded-lg border p-3">
      <div className="flex items-center gap-3">
        <Icon className="size-4 text-primary" />
        <span className="text-sm text-muted-foreground">{label}</span>
      </div>
      <span className="font-medium">{value}</span>
    </div>
  )
}

function AddressRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex items-center justify-between gap-4 rounded-lg border p-3">
      <span className="text-sm text-muted-foreground">{label}</span>
      <code className="truncate text-xs">{value}</code>
    </div>
  )
}

function EmptyState({ title, description }: { title: string; description: string }) {
  return (
    <Card>
      <CardContent className="p-8">
        <p className="font-medium">{title}</p>
        <p className="mt-1 text-sm text-muted-foreground">{description}</p>
      </CardContent>
    </Card>
  )
}

export default App
