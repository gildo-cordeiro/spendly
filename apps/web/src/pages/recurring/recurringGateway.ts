import type { RecurringExpense, RecurringExpenseRequest } from '@spendly/api-client'
import { RecurringExpensesApi } from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'
import { type Profile, useActiveProfile } from '../../profile/profileContext'
import { configuration } from '../expenses/expensesGateway'

export type RecurringGateway = {
  list(includeInactive: boolean): Promise<RecurringExpense[]>
  create(request: RecurringExpenseRequest): Promise<RecurringExpense>
  update(id: string, request: RecurringExpenseRequest): Promise<RecurringExpense>
  deactivate(id: string): Promise<RecurringExpense>
  activate(id: string): Promise<RecurringExpense>
}

export function apiRecurringGateway(session: AuthSession, profile: Profile = 'PERSONAL'): RecurringGateway {
  const recurring = <T>(call: (api: RecurringExpensesApi) => Promise<T>) =>
    session.authorized((token) => call(new RecurringExpensesApi(configuration(token, profile))))
  return {
    list: (includeInactive) => recurring((api) => api.listRecurringExpenses({ includeInactive })),
    create: (request) => recurring((api) => api.createRecurringExpense({ recurringExpenseRequest: request })),
    update: (id, request) => recurring((api) => api.updateRecurringExpense({ id, recurringExpenseRequest: request })),
    deactivate: (id) => recurring((api) => api.deactivateRecurringExpense({ id })),
    activate: (id) => recurring((api) => api.activateRecurringExpense({ id })),
  }
}

export const RecurringGatewayContext = createContext<RecurringGateway | null>(null)

export function useRecurringGateway(): RecurringGateway {
  const provided = use(RecurringGatewayContext)
  const session = useAuthSession()
  const profile = useActiveProfile()
  return useMemo(() => provided ?? apiRecurringGateway(session, profile), [provided, session, profile])
}
