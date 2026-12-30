import type { MascotPreference, Mood } from '@spendly/api-client'
import { Link } from 'react-router'
import { Card } from '../../components/app'
import { useMascotGateway } from '../../mascot/mascotGateway'
import { coupleImage, coupleMoodPoses, defaultMascot, mascotImage, moodLabels, moodPoses } from '../../mascot/mascotCatalog'
import { MascotImage } from '../../mascot/MascotImage'
import { useActiveProfile } from '../../profile/profileContext'
import { ErrorMessage } from '../ErrorMessage'
import { useApiResource } from '../expenses/useApiResource'

type MoodData = { mood: Mood; mascot: MascotPreference | null | undefined }

export function MoodCard({ month }: { month: string }) {
  const gateway = useMascotGateway()
  const profile = useActiveProfile()
  const resource = useApiResource<MoodData>(`mood:${profile}:${month}`, async () => {
    const [mood, mascot] = await Promise.all([
      gateway.mood(month),
      profile === 'COUPLE' ? undefined : gateway.mascot().catch(() => undefined),
    ])
    return { mood, mascot }
  })

  if (resource.failure) {
    return (
      <Card>
        <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
      </Card>
    )
  }
  const data = resource.data
  if (!data) {
    return (
      <Card role="status" className="h-40 animate-pulse bg-secondary/60">
        <span className="sr-only">Carregando humor do mês</span>
      </Card>
    )
  }

  const { mood, mascot } = data
  const label = moodLabels[mood.mood]
  const image =
    profile === 'COUPLE'
      ? coupleImage(coupleMoodPoses[mood.mood])
      : mascotImage(mascot ?? defaultMascot, moodPoses[mood.mood])
  const coupleLabel = moodLabels[mood.mood === 'SAD' ? 'WORRIED' : mood.mood].toLowerCase()
  const alt = profile === 'COUPLE' ? `Penny e Max, humor ${coupleLabel}` : `Seu mascote, humor ${label.toLowerCase()}`
  const welcome = profile === 'PERSONAL' && mascot === null
  return (
    <>
      {welcome && <WelcomeCard />}
      <Card heading={profile === 'COUPLE' ? 'Humor do casal' : 'Humor do mês'}>
        <div className="flex flex-wrap items-center gap-5">
          <MascotImage src={image} alt={alt} className="h-32 w-28 shrink-0" />
          <div className="flex min-w-48 flex-1 flex-col gap-2">
            <p className="text-lg font-semibold">{mood.message}</p>
            <p className="text-sm text-muted-foreground">{label}</p>
            <ul className="flex flex-col gap-1 text-sm">
              {mood.reasons.map((reason) => (
                <li key={reason.code}>{reason.message}</li>
              ))}
            </ul>
          </div>
        </div>
      </Card>
    </>
  )
}

function WelcomeCard() {
  return (
    <Card heading="Boas-vindas">
      <div className="flex flex-wrap items-center gap-5">
        <MascotImage src={mascotImage(defaultMascot, 'acenando')} alt="Penny acenando" className="h-32 w-32 shrink-0" />
        <div className="flex min-w-48 flex-1 flex-col gap-2">
          <p className="text-lg font-semibold">Escolha seu companheiro Spendly!</p>
          <p className="text-sm text-muted-foreground">Penny ou Max, na cor que você quiser. Dá para trocar quando quiser.</p>
          <Link to="/configuracoes" className="text-sm font-medium text-primary underline-offset-4 hover:underline">
            Escolher meu mascote
          </Link>
        </div>
      </div>
    </Card>
  )
}
