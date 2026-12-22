import { fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { describe, expect, it, vi } from 'vitest'
import { Button, Card, CategoryChip, MoneyInput, MonthPicker, Select, Switch, Table, TextInput } from '.'
import { chooseOption } from '../../test/select'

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
  const options = [
    { value: 'pix', label: 'Pix' },
    { value: 'credit', label: 'Cartão de crédito', color: '#5487cc' },
  ]

  it('mostra o placeholder e informa a escolha', async () => {
    const onChange = vi.fn()
    render(<Select label="Forma de pagamento" placeholder="Selecione" options={options} value="" onChange={onChange} />)

    const trigger = screen.getByRole('combobox', { name: 'Forma de pagamento' })
    expect(trigger.textContent).toContain('Selecione')

    await chooseOption(trigger, 'credit')

    expect(onChange).toHaveBeenCalledWith({ target: { value: 'credit' } })
  })

  it('lista as opções e marca a escolhida', async () => {
    render(<Select label="Forma de pagamento" options={options} value="pix" />)

    const trigger = screen.getByRole('combobox', { name: 'Forma de pagamento' })
    expect(trigger.textContent).toContain('Pix')
    fireEvent.keyDown(trigger, { key: 'Enter' })

    const items = await screen.findAllByRole('option')
    expect(items.map((item) => item.textContent)).toEqual(['Pix', 'Cartão de crédito'])
    expect(items[0].getAttribute('aria-selected')).toBe('true')
  })

  it('abre a lista dentro do diálogo que contém o campo', async () => {
    render(
      <dialog open>
        <Select label="Categoria" options={options} value="pix" />
      </dialog>,
    )

    fireEvent.keyDown(screen.getByRole('combobox', { name: 'Categoria' }), { key: 'Enter' })

    const listbox = await screen.findByRole('listbox')
    expect(listbox.closest('dialog')).not.toBeNull()
  })

  it('liga o erro ao campo', () => {
    render(<Select label="Categoria" options={options} value="" error="Escolha uma categoria." />)

    const trigger = screen.getByRole('combobox', { name: 'Categoria' })
    expect(trigger.getAttribute('aria-invalid')).toBe('true')
    expect(trigger.getAttribute('aria-describedby')).toBe(`${trigger.id}-error`)
  })

  it('escolher o placeholder devolve texto vazio', async () => {
    const onChange = vi.fn()
    render(<Select label="Categoria" placeholder="Todas" options={options} value="pix" onChange={onChange} />)

    await chooseOption(screen.getByRole('combobox', { name: 'Categoria' }), '')

    expect(onChange).toHaveBeenCalledWith({ target: { value: '' } })
  })
})

describe('MonthPicker', () => {
  it('mostra o mês e navega pelos botões', () => {
    const onChange = vi.fn()
    render(<MonthPicker value="2026-12" onChange={onChange} />)

    expect(screen.getByRole('button', { name: /Escolher mês/ }).textContent).toContain('Dezembro de 2026')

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

describe('MonthPicker: escolha de mês e ano', () => {
  it('abre a grade, troca o ano e escolhe um mês', () => {
    const onChange = vi.fn()
    render(<MonthPicker value="2026-12" onChange={onChange} />)

    const trigger = screen.getByRole('button', { name: /Escolher mês/ })
    fireEvent.click(trigger)

    const dialog = screen.getByRole('dialog', { name: 'Escolher mês e ano' })
    expect(trigger.getAttribute('aria-expanded')).toBe('true')
    expect(within(dialog).getByRole('button', { name: 'Dezembro de 2026' }).getAttribute('aria-pressed')).toBe('true')
    expect(document.activeElement).toBe(within(dialog).getByRole('button', { name: 'Dezembro de 2026' }))

    fireEvent.click(within(dialog).getByRole('button', { name: 'Ano anterior' }))
    fireEvent.click(within(dialog).getByRole('button', { name: 'Março de 2025' }))

    expect(onChange).toHaveBeenCalledWith('2025-03')
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(document.activeElement).toBe(trigger)
  })

  it('fecha com Escape e respeita os limites', () => {
    render(<MonthPicker value="2026-12" min="2026-06" max="2027-02" onChange={() => {}} />)

    fireEvent.click(screen.getByRole('button', { name: /Escolher mês/ }))
    const dialog = screen.getByRole('dialog')
    expect(within(dialog).getByRole('button', { name: 'Maio de 2026' })).toHaveProperty('disabled', true)
    expect(within(dialog).getByRole('button', { name: 'Ano anterior' })).toHaveProperty('disabled', true)
    fireEvent.click(within(dialog).getByRole('button', { name: 'Próximo ano' }))
    expect(within(dialog).getByRole('button', { name: 'Março de 2027' })).toHaveProperty('disabled', true)
    expect(within(dialog).getByRole('button', { name: 'Próximo ano' })).toHaveProperty('disabled', true)

    fireEvent.keyDown(dialog, { key: 'Escape' })
    expect(screen.queryByRole('dialog')).toBeNull()
  })

  it('fecha ao clicar fora', () => {
    render(<MonthPicker value="2026-12" onChange={() => {}} />)
    fireEvent.click(screen.getByRole('button', { name: /Escolher mês/ }))

    fireEvent.pointerDown(document.body)

    expect(screen.queryByRole('dialog')).toBeNull()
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

describe('Switch', () => {
  it('é um interruptor com nome e devolve o novo estado', () => {
    const onChange = vi.fn()
    render(<Switch label="Mostrar arquivadas" checked={false} onChange={onChange} />)

    fireEvent.click(screen.getByRole('switch', { name: 'Mostrar arquivadas' }))

    expect(onChange).toHaveBeenCalledWith(true)
  })

  it('desabilitado não dispara onChange', () => {
    const onChange = vi.fn()
    render(<Switch label="Fixa" checked disabled onChange={onChange} />)

    const control = screen.getByRole('switch', { name: 'Fixa' })
    fireEvent.click(control)

    expect(control).toHaveProperty('checked', true)
    expect(onChange).not.toHaveBeenCalled()
  })
})
