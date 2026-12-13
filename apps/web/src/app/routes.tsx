import type { RouteObject } from 'react-router'
import { PlaceholderPage } from '../pages/PlaceholderPage'
import { AppLayout } from './AppLayout'
import { RouteError } from './RouteError'

export const routes: RouteObject[] = [
  {
    path: '/',
    element: <AppLayout />,
    errorElement: <RouteError />,
    children: [
      {
        index: true,
        element: <PlaceholderPage title="Dashboard" description="O resumo do mês, gráficos e indicadores do 50/30/20 vão aparecer aqui." />,
      },
      {
        path: 'planilha',
        element: <PlaceholderPage title="Planilha" description="As despesas do mês, com filtros, parcelas e responsáveis, vão aparecer aqui." />,
      },
      {
        path: 'categorias',
        element: <PlaceholderPage title="Categorias" description="Aqui você vai criar, editar e classificar suas categorias no 50/30/20." />,
      },
      {
        path: 'planejamento',
        element: <PlaceholderPage title="Planejamento" description="Receitas, orçamento mensal e a configuração do 50/30/20 vão ficar aqui." />,
      },
      {
        path: 'conta-compartilhada',
        element: <PlaceholderPage title="Conta compartilhada" description="Convites, integrantes e permissões da conta do casal vão ficar aqui." />,
      },
      {
        path: 'configuracoes',
        element: <PlaceholderPage title="Configurações" description="Preferências da sua conta vão ficar aqui." />,
      },
      {
        path: '*',
        element: <PlaceholderPage title="Página não encontrada" description="O endereço acessado não existe. Use o menu para voltar." />,
      },
    ],
  },
]
