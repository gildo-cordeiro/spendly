import { renderToString } from 'react-dom/server'
import { describe, expect, it } from 'vitest'
import App from './App'

describe('App', () => {
  it('mostra o nome do produto', () => {
    expect(renderToString(<App />)).toContain('Spendly')
  })
})
