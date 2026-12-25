const excelBom = '\uFEFF'
const separator = ';'
const lineBreak = '\r\n'
const formulaStarts = ['=', '+', '-', '@', '\t', '\r']

export type CsvCell = string | number | undefined

/** Planilhas executam texto iniciado por esses caracteres como fórmula; o apóstrofo força texto. */
function neutralizeFormula(text: string): string {
  return formulaStarts.some((start) => text.startsWith(start)) ? `'${text}` : text
}

function quote(text: string): string {
  return /[;"\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text
}

/** Números entram como vieram (já formatados pelo chamador); só texto passa pela proteção contra fórmula. */
export function csvCell(cell: CsvCell): string {
  if (cell === undefined) return ''
  return typeof cell === 'number' ? String(cell) : quote(neutralizeFormula(cell))
}

/** CSV que o Excel em português abre direto: UTF-8 com BOM, separador `;` e quebras CRLF. */
export function buildCsv(header: string[], rows: CsvCell[][]): string {
  const lines = [header, ...rows].map((line) => line.map(csvCell).join(separator))
  return excelBom + lines.join(lineBreak) + lineBreak
}

export function downloadCsv(fileName: string, content: string): void {
  const url = URL.createObjectURL(new Blob([content], { type: 'text/csv;charset=utf-8' }))
  const link = document.createElement('a')
  link.href = url
  link.download = fileName
  document.body.append(link)
  link.click()
  link.remove()
  URL.revokeObjectURL(url)
}
