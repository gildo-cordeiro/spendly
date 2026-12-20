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
import type { GetAccountRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new AccountApi(config);

  try {
    const data = await api.getAccount();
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
*AccountApi* | [**getAccount**](docs/AccountApi.md#getaccount) | **GET** /v1/account | Devolve o usuário logado
*AccountApi* | [**getPreferences**](docs/AccountApi.md#getpreferences) | **GET** /v1/account/preferences | Devolve as preferências do usuário logado
*AccountApi* | [**updatePreferences**](docs/AccountApi.md#updatepreferences) | **PUT** /v1/account/preferences | Altera as preferências do usuário logado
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
*BudgetsApi* | [**deleteBudget**](docs/BudgetsApi.md#deletebudget) | **DELETE** /v1/budgets/{month} | Remove o orçamento do mês
*BudgetsApi* | [**getBudget**](docs/BudgetsApi.md#getbudget) | **GET** /v1/budgets/{month} | Devolve o orçamento configurado para o mês
*BudgetsApi* | [**repeatPreviousBudget**](docs/BudgetsApi.md#repeatpreviousbudget) | **POST** /v1/budgets/{month}/repeat-previous | Repete no mês o valor do orçamento mais recente anterior a ele
*BudgetsApi* | [**setBudget**](docs/BudgetsApi.md#setbudget) | **PUT** /v1/budgets/{month} | Define ou altera o orçamento do mês
*CategoriesApi* | [**archiveCategory**](docs/CategoriesApi.md#archivecategory) | **POST** /v1/categories/{id}/archive | Arquiva a categoria
*CategoriesApi* | [**createCategory**](docs/CategoriesApi.md#createcategory) | **POST** /v1/categories | Cria uma categoria
*CategoriesApi* | [**deleteCategory**](docs/CategoriesApi.md#deletecategory) | **DELETE** /v1/categories/{id} | Exclui a categoria
*CategoriesApi* | [**getCategory**](docs/CategoriesApi.md#getcategory) | **GET** /v1/categories/{id} | Devolve uma categoria do perfil ativo
*CategoriesApi* | [**listCategories**](docs/CategoriesApi.md#listcategories) | **GET** /v1/categories | Lista as categorias do perfil ativo, em ordem alfabética
*CategoriesApi* | [**listCategorySpending**](docs/CategoriesApi.md#listcategoryspending) | **GET** /v1/categories/spending | Total gasto por categoria no mês
*CategoriesApi* | [**unarchiveCategory**](docs/CategoriesApi.md#unarchivecategory) | **POST** /v1/categories/{id}/unarchive | Reativa uma categoria arquivada
*CategoriesApi* | [**updateCategory**](docs/CategoriesApi.md#updatecategory) | **PUT** /v1/categories/{id} | Altera nome, cor, ícone e grupo 50/30/20
*ExpensesApi* | [**createExpense**](docs/ExpensesApi.md#createexpense) | **POST** /v1/expenses | Registra uma despesa no perfil ativo, em nome do usuário logado
*ExpensesApi* | [**deleteExpense**](docs/ExpensesApi.md#deleteexpense) | **DELETE** /v1/expenses/{id} | Exclui uma despesa e suas parcelas
*ExpensesApi* | [**getExpense**](docs/ExpensesApi.md#getexpense) | **GET** /v1/expenses/{id} | Devolve uma despesa
*ExpensesApi* | [**listDailyExpenses**](docs/ExpensesApi.md#listdailyexpenses) | **GET** /v1/expenses/daily | Lista as tarefas do dia: parcelas que vencem na data e despesas registradas nela
*ExpensesApi* | [**listExpenses**](docs/ExpensesApi.md#listexpenses) | **GET** /v1/expenses | Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga
*ExpensesApi* | [**payInstallment**](docs/ExpensesApi.md#payinstallment) | **POST** /v1/expenses/{id}/installments/{number}/pay | Marca a parcela como paga
*ExpensesApi* | [**unpayInstallment**](docs/ExpensesApi.md#unpayinstallment) | **POST** /v1/expenses/{id}/installments/{number}/unpay | Volta a parcela para pendente
*ExpensesApi* | [**updateExpense**](docs/ExpensesApi.md#updateexpense) | **PUT** /v1/expenses/{id} | Altera uma despesa
*GoalsApi* | [**archiveGoal**](docs/GoalsApi.md#archivegoal) | **POST** /v1/goals/{id}/archive | Arquiva a meta, preservando o histórico de aportes
*GoalsApi* | [**createGoal**](docs/GoalsApi.md#creategoal) | **POST** /v1/goals | Cria uma meta no perfil ativo
*GoalsApi* | [**createGoalContribution**](docs/GoalsApi.md#creategoalcontribution) | **POST** /v1/goals/{id}/contributions | Registra um aporte manual na meta
*GoalsApi* | [**deleteGoalContribution**](docs/GoalsApi.md#deletegoalcontribution) | **DELETE** /v1/goals/{id}/contributions/{contributionId} | Remove um aporte registrado por engano
*GoalsApi* | [**getGoal**](docs/GoalsApi.md#getgoal) | **GET** /v1/goals/{id} | Devolve uma meta com seus aportes
*GoalsApi* | [**listGoals**](docs/GoalsApi.md#listgoals) | **GET** /v1/goals | Lista as metas do perfil ativo, da mais recente para a mais antiga
*GoalsApi* | [**unarchiveGoal**](docs/GoalsApi.md#unarchivegoal) | **POST** /v1/goals/{id}/unarchive | Reativa uma meta arquivada
*GoalsApi* | [**updateGoal**](docs/GoalsApi.md#updategoal) | **PUT** /v1/goals/{id} | Altera nome, valor e prazo da meta
*HistoryApi* | [**getMonthDistribution**](docs/HistoryApi.md#getmonthdistribution) | **GET** /v1/history/months/{month}/distribution | Distribuição do mês por forma de pagamento e por categoria
*HistoryApi* | [**listMonthlyHistory**](docs/HistoryApi.md#listmonthlyhistory) | **GET** /v1/history/months | Série mensal de despesas, receitas e saldo para um intervalo de meses
*IncomesApi* | [**createIncome**](docs/IncomesApi.md#createincome) | **POST** /v1/incomes | Registra uma receita do usuário logado
*IncomesApi* | [**deleteIncome**](docs/IncomesApi.md#deleteincome) | **DELETE** /v1/incomes/{id} | Exclui uma receita
*IncomesApi* | [**getIncome**](docs/IncomesApi.md#getincome) | **GET** /v1/incomes/{id} | Devolve uma receita
*IncomesApi* | [**listIncomes**](docs/IncomesApi.md#listincomes) | **GET** /v1/incomes | Lista as receitas do mês de referência, da mais recente para a mais antiga
*IncomesApi* | [**updateIncome**](docs/IncomesApi.md#updateincome) | **PUT** /v1/incomes/{id} | Altera uma receita
*MoodApi* | [**getMood**](docs/MoodApi.md#getmood) | **GET** /v1/mood | Humor financeiro do mascote no mês, com os motivos
*PlansApi* | [**deleteMonthlyPlan**](docs/PlansApi.md#deletemonthlyplan) | **DELETE** /v1/plans/{month} | Remove o planejamento do mês
*PlansApi* | [**getMonthlyPlan**](docs/PlansApi.md#getmonthlyplan) | **GET** /v1/plans/{month} | Planejamento 50/30/20 do mês com os indicadores por grupo
*PlansApi* | [**repeatPreviousPlan**](docs/PlansApi.md#repeatpreviousplan) | **POST** /v1/plans/{month}/repeat-previous | Repete no mês a renda e os percentuais do planejamento mais recente anterior a ele
*PlansApi* | [**setMonthlyPlan**](docs/PlansApi.md#setmonthlyplan) | **PUT** /v1/plans/{month} | Define a renda e os percentuais do mês
*RecurringExpensesApi* | [**activateRecurringExpense**](docs/RecurringExpensesApi.md#activaterecurringexpense) | **POST** /v1/recurring-expenses/{id}/activate | Reativa uma despesa fixa desativada
*RecurringExpensesApi* | [**createRecurringExpense**](docs/RecurringExpensesApi.md#createrecurringexpense) | **POST** /v1/recurring-expenses | Cria uma despesa fixa no perfil ativo
*RecurringExpensesApi* | [**deactivateRecurringExpense**](docs/RecurringExpensesApi.md#deactivaterecurringexpense) | **POST** /v1/recurring-expenses/{id}/deactivate | Desativa a despesa fixa; ela sai da previsão
*RecurringExpensesApi* | [**getRecurringExpense**](docs/RecurringExpensesApi.md#getrecurringexpense) | **GET** /v1/recurring-expenses/{id} | Devolve uma despesa fixa
*RecurringExpensesApi* | [**listRecurringExpenses**](docs/RecurringExpensesApi.md#listrecurringexpenses) | **GET** /v1/recurring-expenses | Lista as despesas fixas do perfil ativo, por dia de vencimento
*RecurringExpensesApi* | [**updateRecurringExpense**](docs/RecurringExpensesApi.md#updaterecurringexpense) | **PUT** /v1/recurring-expenses/{id} | Altera uma despesa fixa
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

- [ApiProblem](docs/ApiProblem.md)
- [AuthTokens](docs/AuthTokens.md)
- [Budget](docs/Budget.md)
- [BudgetGroupShare](docs/BudgetGroupShare.md)
- [BudgetRequest](docs/BudgetRequest.md)
- [BudgetStatus](docs/BudgetStatus.md)
- [Category](docs/Category.md)
- [CategoryRequest](docs/CategoryRequest.md)
- [CategoryShare](docs/CategoryShare.md)
- [CategorySpending](docs/CategorySpending.md)
- [ConfirmEmailRequest](docs/ConfirmEmailRequest.md)
- [ConfirmPasswordResetRequest](docs/ConfirmPasswordResetRequest.md)
- [ContributionRequest](docs/ContributionRequest.md)
- [ErrorCode](docs/ErrorCode.md)
- [Expense](docs/Expense.md)
- [ExpenseAuthor](docs/ExpenseAuthor.md)
- [ExpenseRequest](docs/ExpenseRequest.md)
- [FieldViolation](docs/FieldViolation.md)
- [Goal](docs/Goal.md)
- [GoalContribution](docs/GoalContribution.md)
- [GoalDetail](docs/GoalDetail.md)
- [GoalRequest](docs/GoalRequest.md)
- [GroupIndicator](docs/GroupIndicator.md)
- [Income](docs/Income.md)
- [IncomeRequest](docs/IncomeRequest.md)
- [Installment](docs/Installment.md)
- [InstallmentPurchase](docs/InstallmentPurchase.md)
- [InvitationPreview](docs/InvitationPreview.md)
- [InvitationRequest](docs/InvitationRequest.md)
- [InvitationTokenRequest](docs/InvitationTokenRequest.md)
- [LoginRequest](docs/LoginRequest.md)
- [MascotPreference](docs/MascotPreference.md)
- [MascotPreferenceRequest](docs/MascotPreferenceRequest.md)
- [MonthDistribution](docs/MonthDistribution.md)
- [MonthPoint](docs/MonthPoint.md)
- [MonthlyExpense](docs/MonthlyExpense.md)
- [MonthlyPlan](docs/MonthlyPlan.md)
- [MonthlySummary](docs/MonthlySummary.md)
- [Mood](docs/Mood.md)
- [MoodCriteria](docs/MoodCriteria.md)
- [MoodReason](docs/MoodReason.md)
- [NextMonthInstallments](docs/NextMonthInstallments.md)
- [NextMonthRecurring](docs/NextMonthRecurring.md)
- [PasswordResetRequest](docs/PasswordResetRequest.md)
- [PaymentMethodShare](docs/PaymentMethodShare.md)
- [PlanRequest](docs/PlanRequest.md)
- [Preferences](docs/Preferences.md)
- [PreferencesRequest](docs/PreferencesRequest.md)
- [RecurringCommitment](docs/RecurringCommitment.md)
- [RecurringExpense](docs/RecurringExpense.md)
- [RecurringExpenseRequest](docs/RecurringExpenseRequest.md)
- [RefreshTokenRequest](docs/RefreshTokenRequest.md)
- [RegisterRequest](docs/RegisterRequest.md)
- [RegistrantShare](docs/RegistrantShare.md)
- [ResendVerificationRequest](docs/ResendVerificationRequest.md)
- [Session](docs/Session.md)
- [SharedAccount](docs/SharedAccount.md)
- [SharedAccountInvitation](docs/SharedAccountInvitation.md)
- [SharedAccountMember](docs/SharedAccountMember.md)
- [SharedAccountRequest](docs/SharedAccountRequest.md)
- [UpcomingInstallment](docs/UpcomingInstallment.md)
- [User](docs/User.md)
- [WebAuthTokens](docs/WebAuthTokens.md)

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
