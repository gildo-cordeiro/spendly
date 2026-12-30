import type { RouteObject } from 'react-router'
import { GuestOnly, RequireAuth } from '../auth/routeGuards'
import { AuthLayout } from '../pages/auth/AuthLayout'
import { LoginPage } from '../pages/auth/LoginPage'
import { ForgotPasswordPage } from '../pages/auth/ForgotPasswordPage'
import { RegisterPage } from '../pages/auth/RegisterPage'
import { ResetPasswordPage } from '../pages/auth/ResetPasswordPage'
import { VerifyEmailPage } from '../pages/auth/VerifyEmailPage'
import { AuthorizeConnectorPage } from '../pages/connector/AuthorizeConnectorPage'
import { CardInvoicePage } from '../pages/cards/CardInvoicePage'
import { CardsPage } from '../pages/cards/CardsPage'
import { CategoriesPage } from '../pages/categories/CategoriesPage'
import { DashboardPage } from '../pages/dashboard/DashboardPage'
import { ExpensesPage } from '../pages/expenses/ExpensesPage'
import { GoalsPage } from '../pages/goals/GoalsPage'
import { InstallmentSchedulePage } from '../pages/installments/InstallmentSchedulePage'
import { SettingsPage } from '../pages/settings/SettingsPage'
import { PlaceholderPage } from '../pages/PlaceholderPage'
import { PlanningPage } from '../pages/planning/PlanningPage'
import { AcceptInvitationPage } from '../pages/sharedAccount/AcceptInvitationPage'
import { AppLayout } from './AppLayout'
import { MovedToSettings } from './MovedToSettings'
import { RouteError } from './RouteError'

export const routes: RouteObject[] = [
  {
    path: '/',
    element: (
      <RequireAuth>
        <AppLayout />
      </RequireAuth>
    ),
    errorElement: <RouteError />,
    children: [
      {
        index: true,
        element: <DashboardPage />,
      },
      {
        path: 'planilha',
        element: <ExpensesPage />,
      },
      {
        path: 'categorias',
        element: <CategoriesPage />,
      },
      {
        path: 'cartoes',
        element: <CardsPage />,
      },
      {
        path: 'cartoes/:cardId/fatura',
        element: <CardInvoicePage />,
      },
      {
        path: 'parcelas',
        element: <InstallmentSchedulePage />,
      },
      {
        path: 'planejamento',
        element: <PlanningPage />,
      },
      {
        path: 'metas',
        element: <GoalsPage />,
      },
      {
        path: 'conta-compartilhada',
        element: <MovedToSettings />,
      },
      {
        path: 'acerto-de-contas',
        element: <MovedToSettings />,
      },
      {
        path: 'convite',
        element: <AcceptInvitationPage />,
      },
      {
        path: 'configuracoes',
        element: <SettingsPage />,
      },
      {
        path: '*',
        element: <PlaceholderPage title="Página não encontrada" description="O endereço acessado não existe. Use o menu para voltar." />,
      },
    ],
  },
  {
    element: <AuthLayout />,
    errorElement: <RouteError />,
    children: [
      {
        path: 'entrar',
        element: (
          <GuestOnly>
            <LoginPage />
          </GuestOnly>
        ),
      },
      {
        path: 'cadastro',
        element: (
          <GuestOnly>
            <RegisterPage />
          </GuestOnly>
        ),
      },
      {
        path: 'esqueci-minha-senha',
        element: (
          <GuestOnly>
            <ForgotPasswordPage />
          </GuestOnly>
        ),
      },
      {
        path: 'autorizar',
        element: (
          <RequireAuth>
            <AuthorizeConnectorPage />
          </RequireAuth>
        ),
      },
      { path: 'redefinir-senha', element: <ResetPasswordPage /> },
      { path: 'verificar-email', element: <VerifyEmailPage /> },
    ],
  },
]
