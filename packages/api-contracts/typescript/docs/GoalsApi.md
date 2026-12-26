# GoalsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**archiveGoal**](GoalsApi.md#archivegoal) | **POST** /v1/goals/{id}/archive | Arquiva a meta, preservando o histórico de aportes |
| [**createGoal**](GoalsApi.md#creategoal) | **POST** /v1/goals | Cria uma meta no perfil ativo |
| [**createGoalContribution**](GoalsApi.md#creategoalcontribution) | **POST** /v1/goals/{id}/contributions | Guarda dinheiro na meta, tirando-o do saldo do mês |
| [**createGoalWithdrawal**](GoalsApi.md#creategoalwithdrawal) | **POST** /v1/goals/{id}/withdrawals | Retira dinheiro da meta, devolvendo-o ao saldo do mês |
| [**createGoalYieldAdjustment**](GoalsApi.md#creategoalyieldadjustment) | **POST** /v1/goals/{id}/yield-adjustments | Ajusta a reserva ao saldo real do banco |
| [**deleteGoalContribution**](GoalsApi.md#deletegoalcontribution) | **DELETE** /v1/goals/{id}/contributions/{contributionId} | Remove um aporte registrado por engano |
| [**getGoal**](GoalsApi.md#getgoal) | **GET** /v1/goals/{id} | Devolve uma meta com seus aportes |
| [**listGoals**](GoalsApi.md#listgoals) | **GET** /v1/goals | Lista as metas do perfil ativo, da mais recente para a mais antiga |
| [**unarchiveGoal**](GoalsApi.md#unarchivegoal) | **POST** /v1/goals/{id}/unarchive | Reativa uma meta arquivada |
| [**updateGoal**](GoalsApi.md#updategoal) | **PUT** /v1/goals/{id} | Altera nome, valor e prazo da meta |
| [**updateGoalContributionKind**](GoalsApi.md#updategoalcontributionkind) | **PUT** /v1/goals/{id}/contributions/{contributionId}/kind | Marca um depósito como rendimento (ou volta a depósito) |



## archiveGoal

> GoalDetail archiveGoal(id, profile)

Arquiva a meta, preservando o histórico de aportes

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { ArchiveGoalRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies ArchiveGoalRequest;

  try {
    const data = await api.archiveGoal(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## createGoal

> GoalDetail createGoal(goalRequest, profile)

Cria uma meta no perfil ativo

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { CreateGoalRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // GoalRequest
    goalRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies CreateGoalRequest;

  try {
    const data = await api.createGoal(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **goalRequest** | [GoalRequest](GoalRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Created |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## createGoalContribution

> GoalDetail createGoalContribution(id, contributionRequest, profile)

Guarda dinheiro na meta, tirando-o do saldo do mês

É uma transferência: reduz o saldo do mês, sem contar como despesa.

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { CreateGoalContributionRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // ContributionRequest
    contributionRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies CreateGoalContributionRequest;

  try {
    const data = await api.createGoalContribution(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **contributionRequest** | [ContributionRequest](ContributionRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Created |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## createGoalWithdrawal

> GoalDetail createGoalWithdrawal(id, withdrawalRequest, profile)

Retira dinheiro da meta, devolvendo-o ao saldo do mês

É uma transferência: soma ao saldo do mês, sem contar como receita. Não pode passar do guardado.

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { CreateGoalWithdrawalRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // WithdrawalRequest
    withdrawalRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies CreateGoalWithdrawalRequest;

  try {
    const data = await api.createGoalWithdrawal(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **withdrawalRequest** | [WithdrawalRequest](WithdrawalRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Created |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## createGoalYieldAdjustment

> GoalDetail createGoalYieldAdjustment(id, yieldAdjustmentRequest, profile)

Ajusta a reserva ao saldo real do banco

Rendimento a mais vira receita Rendimento e o mesmo valor guardado, sem mudar o saldo do mês. Rendimento a menos só reduz a reserva. Só vale para a reserva de emergência.

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { CreateGoalYieldAdjustmentRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // YieldAdjustmentRequest
    yieldAdjustmentRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies CreateGoalYieldAdjustmentRequest;

  try {
    const data = await api.createGoalYieldAdjustment(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **yieldAdjustmentRequest** | [YieldAdjustmentRequest](YieldAdjustmentRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Created |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## deleteGoalContribution

> GoalDetail deleteGoalContribution(id, contributionId, profile)

Remove um aporte registrado por engano

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { DeleteGoalContributionRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // string
    contributionId: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies DeleteGoalContributionRequest;

  try {
    const data = await api.deleteGoalContribution(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **contributionId** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `*/*`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## getGoal

> GoalDetail getGoal(id, profile)

Devolve uma meta com seus aportes

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { GetGoalRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetGoalRequest;

  try {
    const data = await api.getGoal(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## listGoals

> Array&lt;Goal&gt; listGoals(includeArchived, profile)

Lista as metas do perfil ativo, da mais recente para a mais antiga

Por padrão sem as arquivadas. O progresso vem da soma dos aportes manuais.

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { ListGoalsRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // boolean (optional)
    includeArchived: true,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies ListGoalsRequest;

  try {
    const data = await api.listGoals(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **includeArchived** | `boolean` |  | [Optional] [Defaults to `false`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**Array&lt;Goal&gt;**](Goal.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## unarchiveGoal

> GoalDetail unarchiveGoal(id, profile)

Reativa uma meta arquivada

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { UnarchiveGoalRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UnarchiveGoalRequest;

  try {
    const data = await api.unarchiveGoal(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## updateGoal

> GoalDetail updateGoal(id, goalRequest, profile)

Altera nome, valor e prazo da meta

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { UpdateGoalRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // GoalRequest
    goalRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UpdateGoalRequest;

  try {
    const data = await api.updateGoal(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **goalRequest** | [GoalRequest](GoalRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## updateGoalContributionKind

> GoalDetail updateGoalContributionKind(id, contributionId, contributionKindRequest, profile)

Marca um depósito como rendimento (ou volta a depósito)

Só muda a etiqueta e o ponto de partida da estimativa; valores e saldo do mês não mudam.

### Example

```ts
import {
  Configuration,
  GoalsApi,
} from '@spendly/api-client';
import type { UpdateGoalContributionKindRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new GoalsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // string
    contributionId: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // ContributionKindRequest
    contributionKindRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UpdateGoalContributionKindRequest;

  try {
    const data = await api.updateGoalContributionKind(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **id** | `string` |  | [Defaults to `undefined`] |
| **contributionId** | `string` |  | [Defaults to `undefined`] |
| **contributionKindRequest** | [ContributionKindRequest](ContributionKindRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)

