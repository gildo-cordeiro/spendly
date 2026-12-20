import type { Category } from '@spendly/api-client'
import { Card, Select } from '../../components/ui'
import { budgetGroupLabels, budgetGroups } from '../categories/categoryAppearance'
import { useExpensesGateway } from '../expenses/expensesGateway'
import type { PlanningActions } from './PlanningPage'

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })
const options = budgetGroups.map((group) => ({ value: group, label: budgetGroupLabels[group] }))

export function CategoryGroupsCard({ categories, actions }: { categories: Category[]; actions: PlanningActions }) {
  const gateway = useExpensesGateway()
  const active = categories.filter((category) => !category.archived).sort((a, b) => collator.compare(a.name, b.name))
  return (
    <Card heading="Categorias por grupo">
      <div className="flex flex-col gap-4">
        <p className="text-sm text-muted-foreground">
          O grupo define em qual parte do 50/30/20 os gastos da categoria entram. Mudar o grupo atualiza os indicadores.
        </p>
        {active.length === 0 && <p className="text-sm text-muted-foreground">Nenhuma categoria ativa.</p>}
        {active.map((category) => (
          <Select
            key={category.id}
            label={category.name}
            options={options}
            value={category.budgetGroup}
            disabled={actions.busy}
            onChange={(event) =>
              actions.run(
                () =>
                  gateway.updateCategory(category.id, {
                    name: category.name,
                    color: category.color,
                    icon: category.icon,
                    budgetGroup: event.target.value as Category['budgetGroup'],
                  }),
                `${category.name} agora está em ${budgetGroupLabels[event.target.value as Category['budgetGroup']]}.`,
              )
            }
          />
        ))}
      </div>
    </Card>
  )
}
