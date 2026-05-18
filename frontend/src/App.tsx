import {
  ArrowRight,
  BookOpen,
  CandlestickChart,
  CheckCircle2,
  CircleDollarSign,
  Library,
  PenLine,
  ShieldCheck,
  Wallet,
} from 'lucide-react'
import { useAccount, useConnect, useDisconnect } from 'wagmi'
import SplitText from './components/SplitText'
import { Badge } from './components/ui/badge'
import { Button } from './components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from './components/ui/card'
import { Input } from './components/ui/input'
import { Label } from './components/ui/label'
import { Progress } from './components/ui/progress'
import { Separator } from './components/ui/separator'
import { Tabs, TabsContent, TabsList, TabsTrigger } from './components/ui/tabs'
import { Textarea } from './components/ui/textarea'
import { campaigns, projectMilestones } from './lib/sample-data'
import { deployedContracts } from './lib/contracts'
import './App.css'

function App() {
  const { address, isConnected, chain } = useAccount()
  const { connect, connectors, isPending } = useConnect()
  const { disconnect } = useDisconnect()
  const injectedConnector = connectors[0]

  const shortAddress = address ? `${address.slice(0, 6)}...${address.slice(-4)}` : 'Connect wallet'

  return (
    <main className="min-h-screen bg-background">
      <header className="sticky top-0 z-20 border-b bg-background/85 backdrop-blur">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-4 py-3 sm:px-6 lg:px-8">
          <div className="flex items-center gap-3">
            <div className="grid size-9 place-items-center rounded-lg bg-primary text-primary-foreground">
              <BookOpen className="size-5" />
            </div>
            <div>
              <p className="text-sm font-semibold leading-none">Book3</p>
              <p className="text-xs text-muted-foreground">fund {'->'} read {'->'} market</p>
            </div>
          </div>
          <nav className="hidden items-center gap-6 text-sm text-muted-foreground md:flex">
            <a href="#fund" className="hover:text-foreground">Fund</a>
            <a href="#read" className="hover:text-foreground">Read</a>
            <a href="#market" className="hover:text-foreground">Market</a>
            <a href="#governance" className="hover:text-foreground">Governance</a>
          </nav>
          <Button
            type="button"
            variant={isConnected ? 'outline' : 'default'}
            onClick={() => (isConnected ? disconnect() : connect({ connector: injectedConnector }))}
            disabled={!injectedConnector || isPending}
          >
            <Wallet className="size-4" />
            {isConnected ? shortAddress : 'Connect'}
          </Button>
        </div>
      </header>

      <section className="mx-auto grid max-w-7xl gap-8 px-4 py-10 sm:px-6 lg:grid-cols-[1.05fr_0.95fr] lg:px-8 lg:py-16">
        <div className="flex flex-col justify-center gap-6">
          <Badge className="w-fit" variant="secondary">Ethereum/L2 publishing protocol</Badge>
          <div className="max-w-3xl">
            <SplitText
              text="Community-funded books with on-chain revenue rights."
              tag="h1"
              splitType="words"
              textAlign="left"
              className="text-left text-4xl font-semibold tracking-tight sm:text-6xl"
            />
          </div>
          <p className="max-w-2xl text-lg text-muted-foreground">
            Authors launch campaigns, investors receive book-specific IP tokens, readers buy
            soulbound access, and revenue is distributed through transparent smart contracts.
          </p>
          <div className="flex flex-wrap gap-3">
            <Button asChild size="lg">
              <a href="#fund">
                Explore campaigns
                <ArrowRight className="size-4" />
              </a>
            </Button>
            <Button asChild size="lg" variant="outline">
              <a href="#author">Create book</a>
            </Button>
          </div>
          <div className="grid max-w-2xl grid-cols-2 gap-3 sm:grid-cols-4">
            {projectMilestones.map((item) => (
              <Card key={item.label}>
                <CardContent className="p-4">
                  <p className="text-2xl font-semibold">{item.value}%</p>
                  <p className="text-xs text-muted-foreground">{item.label}</p>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>

        <Card className="overflow-hidden">
          <CardHeader>
            <CardTitle>Protocol Control Room</CardTitle>
            <CardDescription>Live-ready shell for funding, access, claims, and market flows.</CardDescription>
          </CardHeader>
          <CardContent className="space-y-5">
            <div className="rounded-lg border bg-muted/35 p-4">
              <div className="flex items-center justify-between gap-4">
                <div>
                  <p className="text-sm font-medium">Network</p>
                  <p className="text-sm text-muted-foreground">{chain?.name ?? 'No wallet connected'}</p>
                </div>
                <Badge variant={isConnected ? 'default' : 'outline'}>
                  {isConnected ? 'Wallet online' : 'Demo mode'}
                </Badge>
              </div>
            </div>
            <div className="grid gap-3">
              {[
                ['Factory', deployedContracts.bookFactory],
                ['RevenueVault', deployedContracts.revenueVault],
                ['Subgraph', deployedContracts.subgraphUrl],
              ].map(([label, value]) => (
                <div key={label} className="flex items-center justify-between gap-4 rounded-lg border p-3">
                  <span className="text-sm text-muted-foreground">{label}</span>
                  <code className="max-w-[220px] truncate text-xs">{value || 'not configured'}</code>
                </div>
              ))}
            </div>
            <Separator />
            <div className="grid grid-cols-3 gap-3 text-center">
              <FlowStat icon={PenLine} label="Fund" value="3 active" />
              <FlowStat icon={Library} label="Read" value="2 live" />
              <FlowStat icon={CandlestickChart} label="Market" value="1 pool" />
            </div>
          </CardContent>
        </Card>
      </section>

      <section id="fund" className="mx-auto max-w-7xl px-4 pb-12 sm:px-6 lg:px-8">
        <div className="mb-5 flex items-end justify-between gap-4">
          <div>
            <h2 className="text-2xl font-semibold tracking-tight">Campaigns</h2>
            <p className="text-muted-foreground">Demo data now, subgraph-backed list after deployment.</p>
          </div>
          <Button variant="outline">Sync subgraph</Button>
        </div>
        <div className="grid gap-4 lg:grid-cols-3">
          {campaigns.map((campaign) => (
            <Card key={campaign.id}>
              <CardHeader>
                <div className="flex items-center justify-between">
                  <Badge variant="secondary">{campaign.stage}</Badge>
                  <span className="text-sm text-muted-foreground">{campaign.tokenSymbol}</span>
                </div>
                <CardTitle>{campaign.title}</CardTitle>
                <CardDescription>{campaign.summary}</CardDescription>
              </CardHeader>
              <CardContent className="space-y-4">
                <div>
                  <div className="mb-2 flex justify-between text-sm">
                    <span>{campaign.raised} raised</span>
                    <span className="text-muted-foreground">{campaign.goal} goal</span>
                  </div>
                  <Progress value={(campaign.raised / campaign.goal) * 100} />
                </div>
                <div className="grid grid-cols-2 gap-3 text-sm">
                  <Info label="Author" value={campaign.author} />
                  <Info label="Genre" value={campaign.genre} />
                  <Info label="Access" value={`${campaign.accessPrice} USDC`} />
                  <Info label="Market" value={`$${campaign.marketPrice}`} />
                </div>
                <Button className="w-full">Open book flow</Button>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>

      <section id="author" className="mx-auto max-w-7xl px-4 pb-12 sm:px-6 lg:px-8">
        <Tabs defaultValue="create">
          <TabsList>
            <TabsTrigger value="create">Create campaign</TabsTrigger>
            <TabsTrigger value="reader">Reader access</TabsTrigger>
            <TabsTrigger value="claims">Revenue claims</TabsTrigger>
          </TabsList>
          <TabsContent value="create" className="mt-4">
            <Card>
              <CardHeader>
                <CardTitle>Author launch form</CardTitle>
                <CardDescription>Prepared for `BookFactory.createBook` wiring.</CardDescription>
              </CardHeader>
              <CardContent className="grid gap-4 md:grid-cols-2">
                <Field label="Book title" placeholder="The Last Archive" />
                <Field label="IP token symbol" placeholder="ARCHIVE" />
                <Field label="Funding goal" placeholder="1000" />
                <Field label="Access price" placeholder="25" />
                <div className="md:col-span-2">
                  <Label htmlFor="metadata">Metadata URI</Label>
                  <Textarea id="metadata" placeholder="ipfs://book-preview" />
                </div>
                <Button className="w-fit">Prepare transaction</Button>
              </CardContent>
            </Card>
          </TabsContent>
          <TabsContent value="reader" className="mt-4">
            <ActionPanel
              icon={BookOpen}
              title="Buy soulbound access"
              description="Calls campaign.buyAccess after ERC20 approval."
              action="Buy access"
            />
          </TabsContent>
          <TabsContent value="claims" className="mt-4">
            <ActionPanel
              icon={CircleDollarSign}
              title="Claim reader revenue"
              description="Reads RevenueVault.claimable and submits RevenueVault.claim."
              action="Claim revenue"
            />
          </TabsContent>
        </Tabs>
      </section>

      <section id="governance" className="border-t bg-muted/25">
        <div className="mx-auto grid max-w-7xl gap-4 px-4 py-10 sm:px-6 md:grid-cols-3 lg:px-8">
          <ActionPanel
            icon={ShieldCheck}
            title="Governed upgrades"
            description="UUPS registry and protocol vault ownership are designed for Timelock control."
            action="View proposal flow"
          />
          <ActionPanel
            icon={CheckCircle2}
            title="Submission checklist"
            description="Coverage, Slither, gas snapshot, deploy JSON, and L2 verification remain the final hardening lane."
            action="Open readiness"
          />
          <ActionPanel
            icon={CandlestickChart}
            title="Market unlock"
            description="Trading activates seven days after successful funding and publication."
            action="Open market"
          />
        </div>
      </section>
    </main>
  )
}

function Field({ label, placeholder }: { label: string; placeholder: string }) {
  const id = label.toLowerCase().replaceAll(' ', '-')
  return (
    <div>
      <Label htmlFor={id}>{label}</Label>
      <Input id={id} placeholder={placeholder} />
    </div>
  )
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-lg border p-3">
      <p className="text-muted-foreground">{label}</p>
      <p className="font-medium">{value}</p>
    </div>
  )
}

function FlowStat({
  icon: Icon,
  label,
  value,
}: {
  icon: typeof BookOpen
  label: string
  value: string
}) {
  return (
    <div className="rounded-lg border p-3">
      <Icon className="mx-auto mb-2 size-5 text-primary" />
      <p className="text-sm font-medium">{label}</p>
      <p className="text-xs text-muted-foreground">{value}</p>
    </div>
  )
}

function ActionPanel({
  icon: Icon,
  title,
  description,
  action,
}: {
  icon: typeof BookOpen
  title: string
  description: string
  action: string
}) {
  return (
    <Card>
      <CardHeader>
        <div className="mb-2 grid size-10 place-items-center rounded-lg bg-primary/10 text-primary">
          <Icon className="size-5" />
        </div>
        <CardTitle>{title}</CardTitle>
        <CardDescription>{description}</CardDescription>
      </CardHeader>
      <CardContent>
        <Button variant="outline">{action}</Button>
      </CardContent>
    </Card>
  )
}

export default App
