import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { RouterProvider, createBrowserRouter } from 'react-router'
import './index.css'
import { routes } from './app/routes'
import { AuthProvider } from './auth/AuthProvider'
import { apiAuthGateway } from './auth/authGateway'
import { AuthSession } from './auth/authSession'
import { followSystemTheme } from './theme/theme'

followSystemTheme()

const router = createBrowserRouter(routes)
const session = new AuthSession(apiAuthGateway)

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <AuthProvider session={session}>
      <RouterProvider router={router} />
    </AuthProvider>
  </StrictMode>,
)
