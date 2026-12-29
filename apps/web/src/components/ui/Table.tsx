import { ArrowDown, ArrowUp, ChevronsUpDown } from 'lucide-react'
import type { ReactNode } from 'react'
import { cn } from '../../lib/cn'

export type TableColumn<Row> = {
  key: string
  header: string
  headerContent?: ReactNode
  render: (row: Row) => ReactNode
  align?: 'start' | 'end'
  sort?: { direction: 'ascending' | 'descending' | 'none'; onToggle: () => void }
}

const sortIcons = { ascending: ArrowUp, descending: ArrowDown, none: ChevronsUpDown } as const

export type TableFooterRow = {
  key: string
  label: ReactNode
  cells: Record<string, ReactNode>
  highlighted?: boolean
}

type TableProps<Row> = {
  caption: string
  columns: TableColumn<Row>[]
  rows: Row[]
  rowKey: (row: Row) => string
  isSelected?: (row: Row) => boolean
  emptyMessage?: string
  footerRows?: TableFooterRow[]
  className?: string
}

/** Tabela de dados; em telas estreitas as linhas viram cartões rotulados. */
export function Table<Row>({
  caption,
  columns,
  rows,
  rowKey,
  isSelected,
  emptyMessage = 'Nada por aqui ainda.',
  footerRows = [],
  className,
}: TableProps<Row>) {
  const alignClass = (column: TableColumn<Row>) => column.align === 'end' && 'text-right'
  return (
    <div className={cn('overflow-x-auto rounded-2xl border border-border/70 bg-card shadow-card', className)}>
      <table className="w-full border-collapse text-sm">
        <caption className="px-5 pt-5 pb-3 text-left text-base font-semibold tracking-tight">{caption}</caption>
        <thead className="max-sm:sr-only">
          <tr className="border-y border-border/70 bg-muted/60">
            {columns.map((column) => {
              const SortIcon = column.sort && sortIcons[column.sort.direction]
              return (
                <th
                  key={column.key}
                  scope="col"
                  className={cn(
                    'h-11 px-3 text-left text-xs font-semibold tracking-wide whitespace-nowrap text-muted-foreground first:pl-5 last:pr-5',
                    alignClass(column),
                  )}
                  aria-sort={column.sort?.direction}
                >
                  {column.sort && SortIcon ? (
                    <button
                      type="button"
                      className={cn(
                        'group inline-flex h-11 cursor-pointer items-center gap-1 rounded-md outline-none transition-colors hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background',
                        column.sort.direction !== 'none' && 'text-primary-strong',
                      )}
                      onClick={column.sort.onToggle}
                    >
                      {column.header}
                      <SortIcon
                        className={cn(
                          'size-3.5 transition-opacity',
                          column.sort.direction === 'none' && 'opacity-40 group-hover:opacity-100',
                        )}
                        aria-hidden="true"
                      />
                    </button>
                  ) : (
                    (column.headerContent ?? column.header)
                  )}
                </th>
              )
            })}
          </tr>
        </thead>
        <tbody>
          {rows.length === 0 ? (
            <tr>
              <td className="px-4 py-14 text-center text-muted-foreground" colSpan={columns.length}>
                {emptyMessage}
              </td>
            </tr>
          ) : (
            rows.map((row) => (
              <tr
                key={rowKey(row)}
                className={cn(
                  'border-b border-border/60 transition-colors duration-150 last:border-b-0 hover:bg-secondary/40 max-sm:block max-sm:px-5 max-sm:py-3',
                  isSelected?.(row) && 'bg-secondary/60',
                )}
              >
                {columns.map((column) => (
                  <td
                    key={column.key}
                    data-label={column.header}
                    className={cn(
                      'px-3 py-3 first:pl-5 last:pr-5',
                      'max-sm:flex max-sm:items-center max-sm:justify-between max-sm:gap-4 max-sm:px-0 max-sm:py-1.5 max-sm:text-right max-sm:first:pl-0 max-sm:last:pr-0',
                      'max-sm:before:text-left max-sm:before:font-medium max-sm:before:text-muted-foreground max-sm:before:content-[attr(data-label)]',
                      alignClass(column),
                    )}
                  >
                    {column.render(row)}
                  </td>
                ))}
              </tr>
            ))
          )}
        </tbody>
        {footerRows.length > 0 && (
          <tfoot>
            {footerRows.map((footer) => {
              const firstCell = columns.findIndex((column) => column.key in footer.cells)
              const labelSpan = Math.max(firstCell, 1)
              return (
                <tr
                  key={footer.key}
                  className={cn(
                    'border-t border-border/70 text-sm font-semibold max-sm:flex max-sm:flex-wrap max-sm:justify-between max-sm:gap-x-4 max-sm:px-5 max-sm:py-3',
                    footer.highlighted ? 'bg-secondary/70 text-primary-strong' : 'bg-muted/60 text-muted-foreground',
                  )}
                >
                  <th scope="row" colSpan={labelSpan} className="px-3 py-3 text-left first:pl-5 max-sm:p-0">
                    {footer.label}
                  </th>
                  {columns.slice(labelSpan).map((column) =>
                    column.key in footer.cells ? (
                      <td key={column.key} className={cn('px-3 py-3 last:pr-5 max-sm:p-0', alignClass(column))}>
                        <span className="mr-2 text-xs font-medium sm:hidden">{column.header}</span>
                        {footer.cells[column.key]}
                      </td>
                    ) : (
                      <td key={column.key} className="max-sm:hidden" />
                    ),
                  )}
                </tr>
              )
            })}
          </tfoot>
        )}
      </table>
    </div>
  )
}
