import { useApiResource } from '../pages/expenses/useApiResource'
import { useActiveProfile } from '../profile/profileContext'
import { type CouplePose, type MascotPose, coupleImage, defaultMascot, mascotImage } from './mascotCatalog'
import { useMascotGateway } from './mascotGateway'
import { MascotImage } from './MascotImage'

type CompanionProps = {
  pose: MascotPose
  couplePose: CouplePose
  className?: string
  decorative?: boolean
}

export function Companion({ pose, couplePose, className, decorative = false }: CompanionProps) {
  const gateway = useMascotGateway()
  const profile = useActiveProfile()
  const resource = useApiResource(`companion:${profile}`, async () =>
    profile === 'COUPLE' ? null : await gateway.mascot().catch(() => null),
  )

  if (profile === 'COUPLE') {
    return <MascotImage src={coupleImage(couplePose)} alt={decorative ? '' : 'Penny e Max'} className={className} />
  }
  if (resource.data === undefined) return <span className={className} aria-hidden="true" />
  return (
    <MascotImage
      src={mascotImage(resource.data ?? defaultMascot, pose)}
      alt={decorative ? '' : 'Seu mascote'}
      className={className}
    />
  )
}
