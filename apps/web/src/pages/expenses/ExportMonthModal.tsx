import { FileSpreadsheet } from 'lucide-react'
import { Button, DetailsModal } from '../../components/app'
import { downloadCsv } from '../../lib/csv'
import { formatDate } from '../../lib/dates'
import { formatCents } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { ErrorMessage } from '../ErrorMessage'
import { expensesCsvColumns, expensesCsvFileName, expensesToCsv } from './expensesCsv'
import { useExpensesGateway } from './expensesGateway'
import { useApiResource } from './useApiResource'
import type { Profile } from '../../profile/profileContext'

const previewSize = 3
const previewColumns = ['Data', 'Descrição', 'Categoria', 'Parcela', 'Valor do mês', 'Status']

type ExportMonthModalProps = {
  month: string
  profile: Profile
  profileLabel: string
  onClose: () => void
}

export function ExportMonthModal({ month, profile, profileLabel, onClose }: ExportMonthModalProps) {
  const gateway = useExpensesGateway()
  const rows = useApiResource(`export:${month}:${profile}`, () => gateway.listExpenses(month, {}))
  const data = rows.data

  function download() {
    if (!data) return
    downloadCsv(expensesCsvFileName(month, profile), expensesToCsv(data))
  }

  return (
    <DetailsModal title="Exportar o mês" subtitle={`${formatReferenceMonth(month)} · ${profileLabel}`} wide onClose={onClose}>
      <div className="flex flex-col gap-4">
        <p className="text-sm text-muted-foreground">
          Baixa um arquivo CSV com todas as despesas do mês no perfil {profileLabel}, mesmo as que os filtros escondem.
          Abre direto no Excel em português.
        </p>
        <div>
          <p className="mb-2 text-sm font-semibold">Colunas do arquivo</p>
          <ul className="flex flex-wrap gap-1.5">
            {expensesCsvColumns.map((column) => (
              <li key={column} className="rounded-full bg-secondary px-2.5 py-1 text-xs font-medium">
                {column}
              </li>
            ))}
          </ul>
        </div>
        {rows.failure ? (
          <ErrorMessage failure={rows.failure} onRetry={rows.reload} />
        ) : !data ? (
          <p role="status" className="text-sm text-muted-foreground">
            Carregando despesas…
          </p>
        ) : (
          <div>
            <p className="mb-2 text-sm font-semibold">
              Prévia ({Math.min(previewSize, data.length)} de {data.length} {data.length === 1 ? 'linha' : 'linhas'})
            </p>
            {data.length === 0 ? (
              <p className="text-sm text-muted-foreground">Não há despesas neste mês.</p>
            ) : (
              <div
                role="region"
                aria-label="Prévia do arquivo"
                tabIndex={0}
                className="overflow-x-auto rounded-xl border border-border/70"
              >
                <table className="w-full text-left text-xs whitespace-nowrap">
                  <caption className="sr-only">Prévia das primeiras linhas do arquivo</caption>
                  <thead className="bg-secondary/60 text-muted-foreground">
                    <tr>
                      {previewColumns.map((column) => (
                        <th key={column} scope="col" className="px-3 py-2 font-semibold">
                          {column}
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {data.slice(0, previewSize).map(({ expense, installment }) => (
                      <tr key={`${expense.id}-${installment.number}`} className="border-t border-border/60">
                        <td className="px-3 py-2">{formatDate(expense.date)}</td>
                        <td className="px-3 py-2">{expense.description}</td>
                        <td className="px-3 py-2">{expense.category.name}</td>
                        <td className="px-3 py-2">{`${installment.number}/${expense.installmentCount}`}</td>
                        <td className="px-3 py-2 text-right tabular-nums">{formatCents(installment.amountCents)}</td>
                        <td className="px-3 py-2">{installment.paid ? 'Paga' : 'Pendente'}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
            <p className="mt-2 text-xs text-muted-foreground">
              Descrições que começam com = + - ou @ saem como texto, nunca como fórmula.
            </p>
          </div>
        )}
        <div className="form-actions">
          <Button variant="secondary" onClick={onClose}>
            Cancelar
          </Button>
          <Button icon={<FileSpreadsheet aria-hidden="true" />} disabled={!data || data.length === 0} onClick={download}>
            Baixar CSV
          </Button>
        </div>
      </div>
    </DetailsModal>
  )
}
