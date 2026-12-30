import { Eye, Heart, LogOut, Mail, Ticket } from 'lucide-react'
import { Link } from 'react-router'
import { Card } from '../../components/app'
import { buttonVariants } from '../../components/app/buttonVariants'
import { PageHeader } from '../PageHeader'

const benefits = [
  { icon: Heart, text: 'Cada despesa conta uma única vez no orçamento do casal' },
  { icon: Eye, text: 'Todos veem quem registrou cada despesa' },
  { icon: LogOut, text: 'Qualquer um pode sair quando quiser' },
]

export function NoCouple() {
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Crie o perfil do casal"
        description="Registrem despesas, receitas e orçamento juntos, num lugar que os dois veem e editam. Seu perfil Pessoal continua só seu."
      />
      <Card className="flex flex-col gap-5 p-6">
        <ul className="flex flex-col gap-3">
          {benefits.map(({ icon: Icon, text }) => (
            <li key={text} className="flex items-center gap-3 text-sm">
              <Icon className="size-4 shrink-0 text-primary" aria-hidden="true" />
              {text}
            </li>
          ))}
        </ul>
        <div className="flex flex-wrap gap-3">
          <Link to="/configuracoes?aba=casal" className={buttonVariants()}>
            <Mail aria-hidden="true" />
            Convidar por e-mail
          </Link>
          <Link to="/convite" className={buttonVariants({ variant: 'secondary' })}>
            <Ticket aria-hidden="true" />
            Tenho um convite
          </Link>
        </div>
      </Card>
    </div>
  )
}
