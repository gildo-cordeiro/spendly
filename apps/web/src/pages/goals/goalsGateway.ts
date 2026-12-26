import type {
  ContributionKindRequest,
  ContributionRequest,
  Goal,
  GoalDetail,
  GoalRequest,
  WithdrawalRequest,
  YieldAdjustmentRequest,
} from '@spendly/api-client'
import { GoalsApi } from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'
import { type Profile, useActiveProfile } from '../../profile/profileContext'
import { configuration } from '../expenses/expensesGateway'

export type GoalsGateway = {
  list(includeArchived: boolean): Promise<Goal[]>
  get(id: string): Promise<GoalDetail>
  create(request: GoalRequest): Promise<GoalDetail>
  update(id: string, request: GoalRequest): Promise<GoalDetail>
  archive(id: string): Promise<GoalDetail>
  unarchive(id: string): Promise<GoalDetail>
  contribute(id: string, request: ContributionRequest): Promise<GoalDetail>
  withdraw(id: string, request: WithdrawalRequest): Promise<GoalDetail>
  removeContribution(id: string, contributionId: string): Promise<GoalDetail>
  adjustYield(id: string, request: YieldAdjustmentRequest): Promise<GoalDetail>
  setContributionKind(id: string, contributionId: string, request: ContributionKindRequest): Promise<GoalDetail>
}

export function apiGoalsGateway(session: AuthSession, profile: Profile = 'PERSONAL'): GoalsGateway {
  const goals = <T>(call: (api: GoalsApi) => Promise<T>) =>
    session.authorized((token) => call(new GoalsApi(configuration(token, profile))))
  return {
    list: (includeArchived) => goals((api) => api.listGoals({ includeArchived })),
    get: (id) => goals((api) => api.getGoal({ id })),
    create: (request) => goals((api) => api.createGoal({ goalRequest: request })),
    update: (id, request) => goals((api) => api.updateGoal({ id, goalRequest: request })),
    archive: (id) => goals((api) => api.archiveGoal({ id })),
    unarchive: (id) => goals((api) => api.unarchiveGoal({ id })),
    contribute: (id, request) => goals((api) => api.createGoalContribution({ id, contributionRequest: request })),
    withdraw: (id, request) => goals((api) => api.createGoalWithdrawal({ id, withdrawalRequest: request })),
    removeContribution: (id, contributionId) => goals((api) => api.deleteGoalContribution({ id, contributionId })),
    adjustYield: (id, request) => goals((api) => api.createGoalYieldAdjustment({ id, yieldAdjustmentRequest: request })),
    setContributionKind: (id, contributionId, request) =>
      goals((api) => api.updateGoalContributionKind({ id, contributionId, contributionKindRequest: request })),
  }
}

export const GoalsGatewayContext = createContext<GoalsGateway | null>(null)

export function useGoalsGateway(): GoalsGateway {
  const provided = use(GoalsGatewayContext)
  const session = useAuthSession()
  const profile = useActiveProfile()
  return useMemo(() => provided ?? apiGoalsGateway(session, profile), [provided, session, profile])
}
