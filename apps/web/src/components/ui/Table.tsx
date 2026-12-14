import type { ReactNode } from 'react'
import styles from './Table.module.css'

export type TableColumn<Row> = {
  key: string
  header: string
  render: (row: Row) => ReactNode
  align?: 'start' | 'end'
  sort?: { direction: 'ascending' | 'descending' | 'none'; onToggle: () => void }
}

const sortIndicators = { ascending: '↑', descending: '↓', none: '↕' } as const

type TableProps<Row> = {
  caption: string
  columns: TableColumn<Row>[]
  rows: Row[]
  rowKey: (row: Row) => string
  emptyMessage?: string
}

/** Tabela de dados; em telas estreitas as linhas viram cartões rotulados. */
export function Table<Row>({ caption, columns, rows, rowKey, emptyMessage = 'Nada por aqui ainda.' }: TableProps<Row>) {
  const alignClass = (column: TableColumn<Row>) => (column.align === 'end' ? styles.end : undefined)
  return (
    <div className={styles.wrapper}>
      <table className={styles.table}>
        <caption className={styles.caption}>{caption}</caption>
        <thead>
          <tr>
            {columns.map((column) => (
              <th key={column.key} scope="col" className={alignClass(column)} aria-sort={column.sort?.direction}>
                {column.sort ? (
                  <button type="button" className={styles.sortButton} onClick={column.sort.onToggle}>
                    {column.header}
                    <span aria-hidden="true">{sortIndicators[column.sort.direction]}</span>
                  </button>
                ) : (
                  column.header
                )}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.length === 0 ? (
            <tr>
              <td className={styles.empty} colSpan={columns.length}>
                {emptyMessage}
              </td>
            </tr>
          ) : (
            rows.map((row) => (
              <tr key={rowKey(row)}>
                {columns.map((column) => (
                  <td key={column.key} data-label={column.header} className={alignClass(column)}>
                    {column.render(row)}
                  </td>
                ))}
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  )
}
