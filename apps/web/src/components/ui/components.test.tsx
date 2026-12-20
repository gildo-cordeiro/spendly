import { fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { describe, expect, it, vi } from 'vitest'
import { Button, Card, CategoryChip, MoneyInput, MonthPicker, Select, Table, TextInput } from '.'

describe('Button', () => {
  it('é do tipo button por padrão e chama onClick', () => {
    const onClick = vi.fn()
    render(<Button onClick={onClick}>Salvar</Button>)

    const button = screen.getByRole('button', { name: 'Salvar' })
    fireEvent.click(button)

    expect(button).toHaveProperty('type', 'button')
    expect(onClick).toHaveBeenCalledOnce()
  })

  it('carregando fica desabilitado e ocupado', () => {
    const onClick = vi.fn()
    render(
      <Button loading onClick={onClick}>
        Salvar
      </Button>,
    )

    const button = screen.getByRole('button', { name: 'Salvar' })
    fireEvent.click(button)

    expect(button).toHaveProperty('disabled', true)
    expect(button.getAttribute('aria-busy')).toBe('true')
    expect(onClick).not.toHaveBeenCalled()
  })

  it('aplica a variante secundária', () => {
    render(<Button variant="secondary">Cancelar</Button>)

    expect(screen.getByRole('button').dataset.variant).toBe('secondary')
  })
})

describe('Card', () => {
  it('com título vira uma seção rotulada', () => {
    render(<Card heading="Resumo do mês">R$ 0,00</Card>)

    expect(screen.getByRole('region', { name: 'Resumo do mês' })).toBeTruthy()
    expect(screen.getByRole('heading', { name: 'Resumo do mês' })).toBeTruthy()
  })
})

describe('TextInput', () => {
  it('liga rótulo, valor e erro ao campo', () => {
    const onChange = vi.fn()
    render(<TextInput label="Descrição" error="Informe a descrição" onChange={onChange} />)

    const input = screen.getByLabelText('Descrição')
    fireEvent.change(input, { target: { value: 'Mercado' } })

    expect(onChange).toHaveBeenCalledOnce()
    expect(input.getAttribute('aria-invalid')).toBe('true')
    expect(input.getAttribute('aria-describedby')).toBe(screen.getByText('Informe a descrição').id)
  })

  it('aponta a dica quando não há erro', () => {
    render(<TextInput label="Descrição" hint="Até 120 caracteres" />)

    expect(screen.getByLabelText('Descrição').getAttribute('aria-describedby')).toBe(
      screen.getByText('Até 120 caracteres').id,
    )
  })
})

describe('MoneyInput', () => {
  function Controlled({ onValue }: { onValue: (cents: number | null) => void }) {
    const [cents, setCents] = useState<number | null>(null)
    return (
      <MoneyInput
        label="Valor"
        valueCents={cents}
        onChange={(value) => {
          setCents(value)
          onValue(value)
        }}
      />
    )
  }

  it('formata dígitos como centavos e informa o valor', () => {
    const onValue = vi.fn()
    render(<Controlled onValue={onValue} />)

    const input = screen.getByLabelText<HTMLInputElement>('Valor')
    fireEvent.change(input, { target: { value: '123456' } })

    expect(onValue).toHaveBeenLastCalledWith(123456)
    expect(input.value).toBe('1.234,56')
  })

  it('apagar tudo informa null', () => {
    const onValue = vi.fn()
    render(<MoneyInput label="Valor" valueCents={990} onChange={onValue} />)

    fireEvent.change(screen.getByLabelText('Valor'), { target: { value: '' } })

    expect(onValue).toHaveBeenCalledWith(null)
  })
})

describe('Select', () => {
  it('mostra as opções e informa a escolha', () => {
    const onChange = vi.fn()
    render(
      <Select
        label="Forma de pagamento"
        placeholder="Selecione"
        options={[
          { value: 'pix', label: 'Pix' },
          { value: 'credit', label: 'Cartão de crédito' },
        ]}
        onChange={onChange}
      />,
    )

    fireEvent.change(screen.getByLabelText('Forma de pagamento'), { target: { value: 'credit' } })

    expect(screen.getAllByRole('option')).toHaveLength(3)
    expect(onChange).toHaveBeenCalledOnce()
  })
})

describe('MonthPicker', () => {
  it('mostra o mês e navega pelos botões', () => {
    const onChange = vi.fn()
    render(<MonthPicker value="2026-12" onChange={onChange} />)

    expect(screen.getByText('Dezembro de 2026')).toBeTruthy()

    fireEvent.click(screen.getByRole('button', { name: 'Próximo mês' }))
    fireEvent.click(screen.getByRole('button', { name: 'Mês anterior' }))

    expect(onChange.mock.calls).toEqual([['2027-01'], ['2026-11']])
  })

  it('desabilita os botões nos limites', () => {
    render(<MonthPicker value="2026-12" min="2026-12" max="2026-12" onChange={() => {}} />)

    expect(screen.getByRole('button', { name: 'Próximo mês' })).toHaveProperty('disabled', true)
    expect(screen.getByRole('button', { name: 'Mês anterior' })).toHaveProperty('disabled', true)
  })
})

describe('CategoryChip', () => {
  it('alterna a seleção e anuncia o estado', () => {
    const onToggle = vi.fn()
    render(<CategoryChip label="Mercado" selected onToggle={onToggle} />)

    const chip = screen.getByRole('button', { name: 'Mercado' })
    fireEvent.click(chip)

    expect(chip.getAttribute('aria-pressed')).toBe('true')
    expect(onToggle).toHaveBeenCalledWith(false)
  })
})

describe('Table', () => {
  type Expense = { id: string; description: string; amountCents: number }
  const columns = [
    { key: 'description', header: 'Descrição', render: (row: Expense) => row.description },
    { key: 'amount', header: 'Valor', align: 'end' as const, render: (row: Expense) => String(row.amountCents) },
  ]

  it('mostra cabeçalhos, linhas e rótulos para telas estreitas', () => {
    render(
      <Table
        caption="Despesas de dezembro"
        columns={columns}
        rows={[{ id: '1', description: 'Mercado', amountCents: 12000 }]}
        rowKey={(row) => row.id}
      />,
    )

    expect(screen.getByRole('table', { name: 'Despesas de dezembro' })).toBeTruthy()
    expect(screen.getAllByRole('columnheader').map((th) => th.textContent)).toEqual(['Descrição', 'Valor'])
    expect(screen.getByRole('cell', { name: 'Mercado' }).getAttribute('data-label')).toBe('Descrição')
  })

  it('anuncia a ordenação e alterna pelo cabeçalho', () => {
    const onToggle = vi.fn()
    render(
      <Table
        caption="Despesas"
        columns={[{ ...columns[0], sort: { direction: 'ascending', onToggle } }, columns[1]]}
        rows={[]}
        rowKey={(row) => row.id}
      />,
    )

    fireEvent.click(screen.getByRole('button', { name: /Descrição/ }))

    expect(screen.getByRole('columnheader', { name: /Descrição/ }).getAttribute('aria-sort')).toBe('ascending')
    expect(onToggle).toHaveBeenCalledOnce()
  })

  it('mostra a mensagem de vazio', () => {
    render(
      <Table caption="Despesas" columns={columns} rows={[]} rowKey={(row) => row.id} emptyMessage="Nenhuma despesa." />,
    )

    expect(screen.getByRole('cell', { name: 'Nenhuma despesa.' })).toBeTruthy()
  })
})
