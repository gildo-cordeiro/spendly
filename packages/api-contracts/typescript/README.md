# @spendly/api-client@v1

A TypeScript SDK client for the localhost API.

## Usage

First, install the SDK from npm.

```bash
npm install @spendly/api-client --save
```

Next, try it out.


```ts
import {
  Configuration,
  AccountApi,
} from '@spendly/api-client';
import type { ChangePasswordOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new AccountApi(config);

  const body = {
    // ChangePasswordRequest
    changePasswordRequest: ...,
  } satisfies ChangePasswordOperationRequest;

  try {
    const data = await api.changePassword(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```


## Documentation

### API Endpoints

All URIs are relative to *http://localhost*

| Class | Method | HTTP request | Description
| ----- | ------ | ------------ | -------------
*AccountApi* | [**changePassword**](docs/AccountApi.md#changepasswordoperation) | **PUT** /v1/account/password | Troca a senha do usuário logado
*AccountApi* | [**getAccount**](docs/AccountApi.md#getaccount) | **GET** /v1/account | Devolve o usuário logado
*AccountApi* | [**getCoupleAlerts**](docs/AccountApi.md#getcouplealerts) | **GET** /v1/account/couple-alerts | Devolve as preferências dos avisos do casal
*AccountApi* | [**getPreferences**](docs/AccountApi.md#getpreferences) | **GET** /v1/account/preferences | Devolve as preferências do usuário logado
*AccountApi* | [**registerDevice**](docs/AccountApi.md#registerdevice) | **PUT** /v1/account/devices | Registra o aparelho para receber avisos do casal
*AccountApi* | [**unregisterDevice**](docs/AccountApi.md#unregisterdevice) | **DELETE** /v1/account/devices | Remove o aparelho dos avisos do casal
*AccountApi* | [**updateAccount**](docs/AccountApi.md#updateaccountoperation) | **PATCH** /v1/account | Edita o nome do usuário logado
*AccountApi* | [**updateCoupleAlerts**](docs/AccountApi.md#updatecouplealerts) | **PUT** /v1/account/couple-alerts | Altera as preferências dos avisos do casal
*AccountApi* | [**updatePreferences**](docs/AccountApi.md#updatepreferences) | **PUT** /v1/account/preferences | Altera as preferências do usuário logado
*AccountBalanceApi* | [**getAccountBalance**](docs/AccountBalanceApi.md#getaccountbalance) | **GET** /v1/account-balance | Diz se o ponto de partida do saldo da conta já foi informado
*AccountBalanceApi* | [**startAccountBalance**](docs/AccountBalanceApi.md#startaccountbalanceoperation) | **PUT** /v1/account-balance | Informa o saldo da conta hoje, o ponto de partida; daí em diante o saldo é calculado pelos lançamentos
*AuthApi* | [**confirmEmail**](docs/AuthApi.md#confirmemailoperation) | **POST** /v1/auth/email-verification/confirm | Confirma o e-mail com o token recebido
*AuthApi* | [**confirmPasswordReset**](docs/AuthApi.md#confirmpasswordresetoperation) | **POST** /v1/auth/password-reset/confirm | Troca a senha com o token recebido por e-mail
*AuthApi* | [**listSessions**](docs/AuthApi.md#listsessions) | **GET** /v1/auth/sessions | Lista as sessões ativas do usuário
*AuthApi* | [**login**](docs/AuthApi.md#loginoperation) | **POST** /v1/auth/login | Entra com e-mail e senha e abre uma sessão para o dispositivo
*AuthApi* | [**logout**](docs/AuthApi.md#logout) | **POST** /v1/auth/logout | Encerra a sessão do dispositivo dono do refresh token
*AuthApi* | [**refreshTokens**](docs/AuthApi.md#refreshtokens) | **POST** /v1/auth/refresh | Troca o refresh token por um par novo
*AuthApi* | [**register**](docs/AuthApi.md#registeroperation) | **POST** /v1/auth/register | Cria a conta e envia o e-mail de verificação
*AuthApi* | [**requestPasswordReset**](docs/AuthApi.md#requestpasswordreset) | **POST** /v1/auth/password-reset/request | Envia por e-mail o link para criar uma nova senha
*AuthApi* | [**resendVerificationEmail**](docs/AuthApi.md#resendverificationemail) | **POST** /v1/auth/email-verification/resend | Reenvia o e-mail de verificação
*AuthApi* | [**revokeSession**](docs/AuthApi.md#revokesession) | **DELETE** /v1/auth/sessions/{sessionId} | Encerra uma sessão do usuário
*AuthWebApi* | [**webLogin**](docs/AuthWebApi.md#weblogin) | **POST** /v1/auth/web/login | Login da web: devolve o access token e grava o refresh token no cookie spendly_refresh
*AuthWebApi* | [**webLogout**](docs/AuthWebApi.md#weblogout) | **POST** /v1/auth/web/logout | Encerra a sessão do cookie spendly_refresh e apaga o cookie
*AuthWebApi* | [**webRefresh**](docs/AuthWebApi.md#webrefresh) | **POST** /v1/auth/web/refresh | Troca o refresh token do cookie spendly_refresh por um access token novo e um cookie novo
*CardsApi* | [**archiveCard**](docs/CardsApi.md#archivecard) | **POST** /v1/cards/{id}/archive | Arquiva o cartão
*CardsApi* | [**createCard**](docs/CardsApi.md#createcard) | **POST** /v1/cards | Cadastra um cartão
*CardsApi* | [**getCard**](docs/CardsApi.md#getcard) | **GET** /v1/cards/{id} | Devolve um cartão do perfil ativo
*CardsApi* | [**getCardInvoice**](docs/CardsApi.md#getcardinvoice) | **GET** /v1/cards/{id}/invoices/{month} | Devolve a fatura de um cartão em um mês, com as compras
*CardsApi* | [**listCardInvoices**](docs/CardsApi.md#listcardinvoices) | **GET** /v1/cards/invoices | Lista as faturas dos cartões ativos do perfil ativo
*CardsApi* | [**listCards**](docs/CardsApi.md#listcards) | **GET** /v1/cards | Lista os cartões do perfil ativo, em ordem alfabética
*CardsApi* | [**payCardInvoice**](docs/CardsApi.md#paycardinvoice) | **POST** /v1/cards/{id}/invoices/{month}/pay | Marca como pagas as parcelas do cartão que vencem no mês da fatura
*CardsApi* | [**unarchiveCard**](docs/CardsApi.md#unarchivecard) | **POST** /v1/cards/{id}/unarchive | Reativa um cartão arquivado
*CardsApi* | [**unpayCardInvoice**](docs/CardsApi.md#unpaycardinvoice) | **POST** /v1/cards/{id}/invoices/{month}/unpay | Desfaz o pagamento da fatura do mês
*CardsApi* | [**updateCard**](docs/CardsApi.md#updatecard) | **PUT** /v1/cards/{id} | Altera um cartão
*CategoriesApi* | [**archiveCategory**](docs/CategoriesApi.md#archivecategory) | **POST** /v1/categories/{id}/archive | Arquiva a categoria
*CategoriesApi* | [**createCategory**](docs/CategoriesApi.md#createcategory) | **POST** /v1/categories | Cria uma categoria
*CategoriesApi* | [**deleteCategory**](docs/CategoriesApi.md#deletecategory) | **DELETE** /v1/categories/{id} | Exclui a categoria
*CategoriesApi* | [**getCategory**](docs/CategoriesApi.md#getcategory) | **GET** /v1/categories/{id} | Devolve uma categoria do perfil ativo
*CategoriesApi* | [**getCategoryComparison**](docs/CategoriesApi.md#getcategorycomparison) | **GET** /v1/categories/comparison | Compara o gasto por categoria com o mês anterior
*CategoriesApi* | [**listCategories**](docs/CategoriesApi.md#listcategories) | **GET** /v1/categories | Lista as categorias do perfil ativo, em ordem alfabética
*CategoriesApi* | [**listCategorySpending**](docs/CategoriesApi.md#listcategoryspending) | **GET** /v1/categories/spending | Total gasto por categoria no mês
*CategoriesApi* | [**unarchiveCategory**](docs/CategoriesApi.md#unarchivecategory) | **POST** /v1/categories/{id}/unarchive | Reativa uma categoria arquivada
*CategoriesApi* | [**updateCategory**](docs/CategoriesApi.md#updatecategory) | **PUT** /v1/categories/{id} | Altera nome, cor, ícone e grupo 50/30/20
*ConnectorsApi* | [**decideConnectorAuthorization**](docs/ConnectorsApi.md#decideconnectorauthorization) | **POST** /v1/oauth/consent | Autoriza ou recusa o aplicativo e devolve o endereço de retorno
*ConnectorsApi* | [**previewConnectorAuthorization**](docs/ConnectorsApi.md#previewconnectorauthorization) | **GET** /v1/oauth/consent | Mostra quem pede acesso à conta e o que será liberado
*ExpensesApi* | [**createExpense**](docs/ExpensesApi.md#createexpense) | **POST** /v1/expenses | Registra uma despesa no perfil ativo, em nome do usuário logado
*ExpensesApi* | [**deleteExpense**](docs/ExpensesApi.md#deleteexpense) | **DELETE** /v1/expenses/{id} | Exclui uma despesa e suas parcelas
*ExpensesApi* | [**getExpense**](docs/ExpensesApi.md#getexpense) | **GET** /v1/expenses/{id} | Devolve uma despesa
*ExpensesApi* | [**listDailyExpenses**](docs/ExpensesApi.md#listdailyexpenses) | **GET** /v1/expenses/daily | Lista as tarefas do dia: parcelas que vencem na data e despesas compradas nela
*ExpensesApi* | [**listExpenses**](docs/ExpensesApi.md#listexpenses) | **GET** /v1/expenses | Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga
*ExpensesApi* | [**moveExpense**](docs/ExpensesApi.md#moveexpenseoperation) | **POST** /v1/expenses/{id}/move | Move a despesa do perfil ativo para o outro perfil (pessoal ou casal)
*ExpensesApi* | [**payInstallment**](docs/ExpensesApi.md#payinstallment) | **POST** /v1/expenses/{id}/installments/{number}/pay | Marca a parcela como paga
*ExpensesApi* | [**unpayInstallment**](docs/ExpensesApi.md#unpayinstallment) | **POST** /v1/expenses/{id}/installments/{number}/unpay | Volta a parcela para pendente
*ExpensesApi* | [**updateExpense**](docs/ExpensesApi.md#updateexpense) | **PUT** /v1/expenses/{id} | Altera uma despesa
*GoalsApi* | [**archiveGoal**](docs/GoalsApi.md#archivegoal) | **POST** /v1/goals/{id}/archive | Arquiva a meta, preservando o histórico de aportes
*GoalsApi* | [**createGoal**](docs/GoalsApi.md#creategoal) | **POST** /v1/goals | Cria uma meta no perfil ativo
*GoalsApi* | [**createGoalContribution**](docs/GoalsApi.md#creategoalcontribution) | **POST** /v1/goals/{id}/contributions | Guarda dinheiro na meta, tirando-o do saldo do mês
*GoalsApi* | [**createGoalWithdrawal**](docs/GoalsApi.md#creategoalwithdrawal) | **POST** /v1/goals/{id}/withdrawals | Retira dinheiro da meta, devolvendo-o ao saldo do mês
*GoalsApi* | [**createGoalYieldAdjustment**](docs/GoalsApi.md#creategoalyieldadjustment) | **POST** /v1/goals/{id}/yield-adjustments | Ajusta a reserva ao saldo real do banco
*GoalsApi* | [**deleteGoalContribution**](docs/GoalsApi.md#deletegoalcontribution) | **DELETE** /v1/goals/{id}/contributions/{contributionId} | Remove um aporte registrado por engano
*GoalsApi* | [**getGoal**](docs/GoalsApi.md#getgoal) | **GET** /v1/goals/{id} | Devolve uma meta com seus aportes
*GoalsApi* | [**listGoals**](docs/GoalsApi.md#listgoals) | **GET** /v1/goals | Lista as metas do perfil ativo, da mais recente para a mais antiga
*GoalsApi* | [**unarchiveGoal**](docs/GoalsApi.md#unarchivegoal) | **POST** /v1/goals/{id}/unarchive | Reativa uma meta arquivada
*GoalsApi* | [**updateGoal**](docs/GoalsApi.md#updategoal) | **PUT** /v1/goals/{id} | Altera nome, valor e prazo da meta
*GoalsApi* | [**updateGoalContributionKind**](docs/GoalsApi.md#updategoalcontributionkind) | **PUT** /v1/goals/{id}/contributions/{contributionId}/kind | Marca um depósito como rendimento (ou volta a depósito)
*HistoryApi* | [**getMonthDistribution**](docs/HistoryApi.md#getmonthdistribution) | **GET** /v1/history/months/{month}/distribution | Distribuição do mês por forma de pagamento e por categoria
*HistoryApi* | [**listMonthlyHistory**](docs/HistoryApi.md#listmonthlyhistory) | **GET** /v1/history/months | Série mensal de despesas, receitas e saldo para um intervalo de meses
*IncomesApi* | [**createIncome**](docs/IncomesApi.md#createincome) | **POST** /v1/incomes | Registra uma receita do usuário logado
*IncomesApi* | [**deleteIncome**](docs/IncomesApi.md#deleteincome) | **DELETE** /v1/incomes/{id} | Exclui uma receita
*IncomesApi* | [**getIncome**](docs/IncomesApi.md#getincome) | **GET** /v1/incomes/{id} | Devolve uma receita
*IncomesApi* | [**listIncomes**](docs/IncomesApi.md#listincomes) | **GET** /v1/incomes | Lista as receitas do mês de referência, da mais recente para a mais antiga
*IncomesApi* | [**markIncomeReceived**](docs/IncomesApi.md#markincomereceived) | **POST** /v1/incomes/{id}/received | Marca como já recebida uma receita com data futura, para o saldo da conta contá-la hoje
*IncomesApi* | [**updateIncome**](docs/IncomesApi.md#updateincome) | **PUT** /v1/incomes/{id} | Altera uma receita
*InstallmentsApi* | [**getInstallmentSchedule**](docs/InstallmentsApi.md#getinstallmentschedule) | **GET** /v1/installments/schedule | Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba
*MoodApi* | [**getMood**](docs/MoodApi.md#getmood) | **GET** /v1/mood | Humor financeiro do mascote no mês, com os motivos
*PlansApi* | [**deleteMonthlyPlan**](docs/PlansApi.md#deletemonthlyplan) | **DELETE** /v1/plans/{month} | Volta o mês para os percentuais padrão 50/30/20
*PlansApi* | [**getMonthlyPlan**](docs/PlansApi.md#getmonthlyplan) | **GET** /v1/plans/{month} | Planejamento 50/30/20 do mês com os indicadores por grupo
*PlansApi* | [**repeatPreviousPlan**](docs/PlansApi.md#repeatpreviousplan) | **POST** /v1/plans/{month}/repeat-previous | Repete no mês os percentuais do planejamento mais recente anterior a ele
*PlansApi* | [**setMonthlyPlan**](docs/PlansApi.md#setmonthlyplan) | **PUT** /v1/plans/{month} | Define os percentuais do mês
*SalaryDaysApi* | [**getSalaryDays**](docs/SalaryDaysApi.md#getsalarydays) | **GET** /v1/salary-days | Dias do mês em que o salário cai, com sugestões das receitas fixas
*SalaryDaysApi* | [**setSalaryDays**](docs/SalaryDaysApi.md#setsalarydaysoperation) | **PUT** /v1/salary-days | Define os dias do mês em que o salário cai
*SettlementApi* | [**createSettlementPayment**](docs/SettlementApi.md#createsettlementpayment) | **POST** /v1/shared-account/settlement/payments | Registra um acerto entre os dois do casal
*SettlementApi* | [**deleteSettlementPayment**](docs/SettlementApi.md#deletesettlementpayment) | **DELETE** /v1/shared-account/settlement/payments/{id} | Remove um acerto registrado
*SettlementApi* | [**getSettlement**](docs/SettlementApi.md#getsettlement) | **GET** /v1/shared-account/settlement | Devolve o acerto de contas do casal no mês
*SettlementApi* | [**updateSettlementSettings**](docs/SettlementApi.md#updatesettlementsettings) | **PUT** /v1/shared-account/settlement/settings | Liga ou desliga o acerto e define a regra de divisão
*SharedAccountApi* | [**acceptSharedAccountInvitation**](docs/SharedAccountApi.md#acceptsharedaccountinvitation) | **POST** /v1/shared-account/invitations/accept | Aceita o convite e entra na conta compartilhada
*SharedAccountApi* | [**cancelSharedAccountInvitation**](docs/SharedAccountApi.md#cancelsharedaccountinvitation) | **DELETE** /v1/shared-account/invitations/{id} | Cancela um convite pendente
*SharedAccountApi* | [**createSharedAccount**](docs/SharedAccountApi.md#createsharedaccount) | **POST** /v1/shared-account | Cria a conta compartilhada
*SharedAccountApi* | [**declineSharedAccountInvitation**](docs/SharedAccountApi.md#declinesharedaccountinvitation) | **POST** /v1/shared-account/invitations/decline | Recusa o convite
*SharedAccountApi* | [**getSharedAccount**](docs/SharedAccountApi.md#getsharedaccount) | **GET** /v1/shared-account | Devolve a conta compartilhada do usuário logado
*SharedAccountApi* | [**inspectSharedAccountInvitation**](docs/SharedAccountApi.md#inspectsharedaccountinvitation) | **POST** /v1/shared-account/invitations/inspect | Mostra quem convidou e para qual conta, antes de aceitar
*SharedAccountApi* | [**inviteToSharedAccount**](docs/SharedAccountApi.md#invitetosharedaccount) | **POST** /v1/shared-account/invitations | Convida uma pessoa por e-mail para a conta compartilhada
*SharedAccountApi* | [**leaveSharedAccount**](docs/SharedAccountApi.md#leavesharedaccount) | **DELETE** /v1/shared-account/membership | Sai da conta compartilhada
*SharedAccountApi* | [**listSharedAccountInvitations**](docs/SharedAccountApi.md#listsharedaccountinvitations) | **GET** /v1/shared-account/invitations | Lista os convites pendentes da conta
*SummariesApi* | [**getMonthlySummary**](docs/SummariesApi.md#getmonthlysummary) | **GET** /v1/summaries/{month} | Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas


### Models

- [AccountBalance](docs/AccountBalance.md)
- [ApiProblem](docs/ApiProblem.md)
- [AuthTokens](docs/AuthTokens.md)
- [BudgetGroupShare](docs/BudgetGroupShare.md)
- [BudgetStatus](docs/BudgetStatus.md)
- [Card](docs/Card.md)
- [CardInvoice](docs/CardInvoice.md)
- [CardInvoiceDetail](docs/CardInvoiceDetail.md)
- [CardInvoicePurchase](docs/CardInvoicePurchase.md)
- [CardInvoiceSummary](docs/CardInvoiceSummary.md)
- [CardRequest](docs/CardRequest.md)
- [Category](docs/Category.md)
- [CategoryChange](docs/CategoryChange.md)
- [CategoryComparison](docs/CategoryComparison.md)
- [CategoryLimit](docs/CategoryLimit.md)
- [CategoryRequest](docs/CategoryRequest.md)
- [CategoryShare](docs/CategoryShare.md)
- [CategorySpending](docs/CategorySpending.md)
- [ChangePasswordRequest](docs/ChangePasswordRequest.md)
- [ConfirmEmailRequest](docs/ConfirmEmailRequest.md)
- [ConfirmPasswordResetRequest](docs/ConfirmPasswordResetRequest.md)
- [ConnectorAuthorizationDecision](docs/ConnectorAuthorizationDecision.md)
- [ConnectorAuthorizationPreview](docs/ConnectorAuthorizationPreview.md)
- [ConnectorAuthorizationRequest](docs/ConnectorAuthorizationRequest.md)
- [ConnectorAuthorizationResult](docs/ConnectorAuthorizationResult.md)
- [ContributionKindRequest](docs/ContributionKindRequest.md)
- [ContributionRequest](docs/ContributionRequest.md)
- [CoupleAlerts](docs/CoupleAlerts.md)
- [CoupleAlertsRequest](docs/CoupleAlertsRequest.md)
- [DeviceTokenRequest](docs/DeviceTokenRequest.md)
- [ErrorCode](docs/ErrorCode.md)
- [Expense](docs/Expense.md)
- [ExpenseAuthor](docs/ExpenseAuthor.md)
- [ExpenseRequest](docs/ExpenseRequest.md)
- [FieldViolation](docs/FieldViolation.md)
- [ForecastDayTotal](docs/ForecastDayTotal.md)
- [ForecastItem](docs/ForecastItem.md)
- [ForecastPeriod](docs/ForecastPeriod.md)
- [ForecastShares](docs/ForecastShares.md)
- [Goal](docs/Goal.md)
- [GoalContribution](docs/GoalContribution.md)
- [GoalDetail](docs/GoalDetail.md)
- [GoalRequest](docs/GoalRequest.md)
- [GroupIndicator](docs/GroupIndicator.md)
- [Income](docs/Income.md)
- [IncomeRequest](docs/IncomeRequest.md)
- [Installment](docs/Installment.md)
- [InstallmentPurchase](docs/InstallmentPurchase.md)
- [InstallmentSchedule](docs/InstallmentSchedule.md)
- [InvitationPreview](docs/InvitationPreview.md)
- [InvitationRequest](docs/InvitationRequest.md)
- [InvitationTokenRequest](docs/InvitationTokenRequest.md)
- [LoginRequest](docs/LoginRequest.md)
- [MascotPreference](docs/MascotPreference.md)
- [MascotPreferenceRequest](docs/MascotPreferenceRequest.md)
- [MonthDistribution](docs/MonthDistribution.md)
- [MonthEndForecast](docs/MonthEndForecast.md)
- [MonthPoint](docs/MonthPoint.md)
- [MonthlyExpense](docs/MonthlyExpense.md)
- [MonthlyPlan](docs/MonthlyPlan.md)
- [MonthlySummary](docs/MonthlySummary.md)
- [Mood](docs/Mood.md)
- [MoodCriteria](docs/MoodCriteria.md)
- [MoodReason](docs/MoodReason.md)
- [MoveExpenseRequest](docs/MoveExpenseRequest.md)
- [NextMonthInstallments](docs/NextMonthInstallments.md)
- [NextMonthRecurring](docs/NextMonthRecurring.md)
- [PasswordResetRequest](docs/PasswordResetRequest.md)
- [Payable](docs/Payable.md)
- [PaymentMethodShare](docs/PaymentMethodShare.md)
- [PendingIncome](docs/PendingIncome.md)
- [PlanRequest](docs/PlanRequest.md)
- [Preferences](docs/Preferences.md)
- [PreferencesRequest](docs/PreferencesRequest.md)
- [RecurringCommitment](docs/RecurringCommitment.md)
- [RefreshTokenRequest](docs/RefreshTokenRequest.md)
- [RegisterRequest](docs/RegisterRequest.md)
- [RegistrantShare](docs/RegistrantShare.md)
- [ResendVerificationRequest](docs/ResendVerificationRequest.md)
- [SalaryDays](docs/SalaryDays.md)
- [SalarySuggestion](docs/SalarySuggestion.md)
- [ScheduleCardTotal](docs/ScheduleCardTotal.md)
- [ScheduleItem](docs/ScheduleItem.md)
- [ScheduleMonth](docs/ScheduleMonth.md)
- [SchedulePurchase](docs/SchedulePurchase.md)
- [Session](docs/Session.md)
- [SetSalaryDaysRequest](docs/SetSalaryDaysRequest.md)
- [Settlement](docs/Settlement.md)
- [SettlementExpense](docs/SettlementExpense.md)
- [SettlementMember](docs/SettlementMember.md)
- [SettlementPayment](docs/SettlementPayment.md)
- [SettlementPaymentRequest](docs/SettlementPaymentRequest.md)
- [SettlementPerson](docs/SettlementPerson.md)
- [SettlementRule](docs/SettlementRule.md)
- [SettlementSettingsRequest](docs/SettlementSettingsRequest.md)
- [SettlementSplitRequest](docs/SettlementSplitRequest.md)
- [SharedAccount](docs/SharedAccount.md)
- [SharedAccountInvitation](docs/SharedAccountInvitation.md)
- [SharedAccountMember](docs/SharedAccountMember.md)
- [SharedAccountRequest](docs/SharedAccountRequest.md)
- [Spendable](docs/Spendable.md)
- [StartAccountBalanceRequest](docs/StartAccountBalanceRequest.md)
- [UpcomingInstallment](docs/UpcomingInstallment.md)
- [UpdateAccountRequest](docs/UpdateAccountRequest.md)
- [User](docs/User.md)
- [WebAuthTokens](docs/WebAuthTokens.md)
- [WithdrawalRequest](docs/WithdrawalRequest.md)
- [YieldAdjustmentRequest](docs/YieldAdjustmentRequest.md)
- [YieldEstimate](docs/YieldEstimate.md)

### Authorization


Authentication schemes defined for the API:
<a id="bearerAuth"></a>
#### bearerAuth


- **Type**: HTTP Bearer Token authentication (JWT)

## About

This TypeScript SDK client supports the [Fetch API](https://fetch.spec.whatwg.org/)
and is automatically generated by the
[OpenAPI Generator](https://openapi-generator.tech) project:

- API version: `v1`
- Package version: `v1`
- Generator version: `7.28.0`
- Build package: `org.openapitools.codegen.languages.TypeScriptFetchClientCodegen`

The generated npm module supports the following:

- Environments
  * Node.js
  * Webpack
  * Browserify
- Language levels
  * ES5 - you must have a Promises/A+ library installed
  * ES6
- Module systems
  * CommonJS
  * ES6 module system


## Development

### Building

To build the TypeScript source code, you need to have Node.js and npm installed.
After cloning the repository, navigate to the project directory and run:

```bash
npm install
npm run build
```

### Publishing

Once you've built the package, you can publish it to npm:

```bash
npm publish
```

## License

[]()
