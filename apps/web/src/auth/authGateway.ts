import {
  AccountApi,
  AuthApi,
  AuthWebApi,
  Configuration,
  type User,
  type WebAuthTokens,
} from '@spendly/api-client'
import { apiBasePath, apiConfiguration } from '../api/apiClient'

export type RegistrationData = {
  name: string
  email: string
  password: string
}

/** Chamadas de autenticação usadas pela sessão e pelas telas públicas. */
export type AuthGateway = {
  register(data: RegistrationData): Promise<User>
  confirmEmail(token: string): Promise<void>
  requestPasswordReset(email: string): Promise<void>
  confirmPasswordReset(token: string, newPassword: string): Promise<void>
  login(email: string, password: string): Promise<WebAuthTokens>
  refresh(): Promise<WebAuthTokens>
  logout(): Promise<void>
  account(accessToken: string): Promise<User>
  updateName(accessToken: string, name: string): Promise<User>
  changePassword(accessToken: string, currentPassword: string, newPassword: string): Promise<void>
}

const deviceName = 'Navegador'

export const apiAuthGateway: AuthGateway = {
  register: (data) => new AuthApi(apiConfiguration).register({ registerRequest: data }),
  confirmEmail: (token) => new AuthApi(apiConfiguration).confirmEmail({ confirmEmailRequest: { token } }),
  requestPasswordReset: (email) =>
    new AuthApi(apiConfiguration).requestPasswordReset({ passwordResetRequest: { email } }),
  confirmPasswordReset: (token, newPassword) =>
    new AuthApi(apiConfiguration).confirmPasswordReset({ confirmPasswordResetRequest: { token, newPassword } }),
  login: (email, password) =>
    new AuthWebApi(apiConfiguration).webLogin({ loginRequest: { email, password, deviceName } }),
  refresh: () => new AuthWebApi(apiConfiguration).webRefresh(),
  logout: () => new AuthWebApi(apiConfiguration).webLogout(),
  account: (accessToken) =>
    new AccountApi(new Configuration({ basePath: apiBasePath, accessToken })).getAccount(),
  updateName: (accessToken, name) =>
    new AccountApi(new Configuration({ basePath: apiBasePath, accessToken })).updateAccount({
      updateAccountRequest: { name },
    }),
  changePassword: (accessToken, currentPassword, newPassword) =>
    new AccountApi(new Configuration({ basePath: apiBasePath, accessToken })).changePassword({
      changePasswordRequest: { currentPassword, newPassword },
    }),
}
