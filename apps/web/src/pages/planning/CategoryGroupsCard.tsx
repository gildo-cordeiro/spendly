import type { Category } from '@spendly/api-client'
import { ChevronDown } from 'lucide-react'
import { useState } from 'react'
import { Card } from '../../components/ui'
import { cn } from '../../lib/cn'
import { CategoryBadge } from '../categories/CategoryBadge'
import { type BudgetGroup, budgetGroupLabels, budgetGroups } from '../categories/categoryAppearance'
import { useExpensesGateway } from '../expenses/expensesGateway'
import type { PlanningActions } from './PlanningPage'

const wideScreen = '(min-width: 900px)'
const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })

const groupInitials: Record<BudgetGroup, string> = { NEEDS: 'N', WANTS: 'D', SAVINGS: 'P', UNCLASSIFIED: '–' }

export function CategoryGroupsCard({ categories, actions }: { categories: Category[]; actions: PlanningActions }) {
  const gateway = useExpensesGateway()
  const [open, setOpen] = useState(() => window.matchMedia?.(wideScreen).matches ?? false)
  const active = categories.filter((category) => !category.archived).sort((a, b) => collator.compare(a.name, b.name))

  function move(category: Category, budgetGroup: BudgetGroup) {
    if (budgetGroup === category.budgetGroup) return
    actions.run(
      () =>
        gateway.updateCategory(category.id, {
          name: category.name,
          color: category.color,
          icon: category.icon,
          budgetGroup,
        }),
      `${category.name} agora está em ${budgetGroupLabels[budgetGroup]}.`,
    )
  }

  return (
    <Card heading="Categorias por grupo" className="desk:col-span-2">
      <div className="flex flex-col gap-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <ul className="flex flex-wrap gap-2 text-sm" aria-label="Categorias em cada grupo">
            {budgetGroups.map((group) => {
              const count = active.filter((category) => category.budgetGroup === group).length
              return (
                count > 0 && (
                  <li key={group} className="rounded-full bg-secondary px-3 py-1 text-secondary-foreground">
                    {budgetGroupLabels[group]} <span className="font-semibold tabular-nums">{count}</span>
                  </li>
                )
              )
            })}
          </ul>
          <button
            type="button"
            aria-expanded={open}
            onClick={() => setOpen((value) => !value)}
            className="inline-flex h-9 cursor-pointer items-center gap-1.5 rounded-full px-3 text-sm font-medium text-primary outline-none hover:bg-secondary focus-visible:ring-2 focus-visible:ring-ring"
          >
            {open ? 'Ocultar' : 'Ajustar grupos'}
            <ChevronDown className={cn('size-4 transition-transform', open && 'rotate-180')} aria-hidden="true" />
          </button>
        </div>
        {open && (
          <>
            <p className="text-sm text-muted-foreground">
              O grupo define em qual parte do 50/30/20 os gastos da categoria entram.{' '}
              {budgetGroups.map((group) => `${groupInitials[group]} ${budgetGroupLabels[group]}`).join(' · ')}.
            </p>
            {active.length === 0 && <p className="text-sm text-muted-foreground">Nenhuma categoria ativa.</p>}
            <ul className="grid gap-x-8 gap-y-1 desk:grid-cols-2">
              {active.map((category) => (
                <li key={category.id} className="flex items-center justify-between gap-3 border-b border-border/60 py-2">
                  <span className="flex min-w-0 items-center gap-3 text-sm font-medium">
                    <CategoryBadge icon={category.icon} color={category.color} className="size-8 rounded-lg [&_svg]:size-4" />
                    <span className="truncate">{category.name}</span>
                  </span>
                  <div role="radiogroup" aria-label={category.name} className="flex shrink-0 rounded-full bg-secondary p-0.5">
                    {budgetGroups.map((group) => {
                      const selected = category.budgetGroup === group
                      return (
                        <button
                          key={group}
                          type="button"
                          role="radio"
                          aria-checked={selected}
                          aria-label={budgetGroupLabels[group]}
                          title={budgetGroupLabels[group]}
                          disabled={actions.busy}
                          onClick={() => move(category, group)}
                          className={cn(
                            'size-8 cursor-pointer rounded-full text-xs font-semibold text-muted-foreground outline-none transition-colors focus-visible:ring-2 focus-visible:ring-ring disabled:cursor-not-allowed',
                            selected && 'bg-card text-primary shadow-xs',
                          )}
                        >
                          {groupInitials[group]}
                        </button>
                      )
                    })}
                  </div>
                </li>
              ))}
            </ul>
          </>
        )}
      </div>
    </Card>
  )
}
