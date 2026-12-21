# CardsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**archiveCard**](CardsApi.md#archivecard) | **POST** /v1/cards/{id}/archive | Arquiva o cartão |
| [**createCard**](CardsApi.md#createcard) | **POST** /v1/cards | Cadastra um cartão |
| [**getCard**](CardsApi.md#getcard) | **GET** /v1/cards/{id} | Devolve um cartão do perfil ativo |
| [**listCards**](CardsApi.md#listcards) | **GET** /v1/cards | Lista os cartões do perfil ativo, em ordem alfabética |
| [**unarchiveCard**](CardsApi.md#unarchivecard) | **POST** /v1/cards/{id}/unarchive | Reativa um cartão arquivado |
| [**updateCard**](CardsApi.md#updatecard) | **PUT** /v1/cards/{id} | Altera um cartão |



## archiveCard

> Card archiveCard(id, profile)

Arquiva o cartão

Some da lista padrão e de novas despesas, mas o histórico continua ligado a ele.

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { ArchiveCardRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies ArchiveCardRequest;

  try {
    const data = await api.archiveCard(body);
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

[**Card**](Card.md)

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


## createCard

> Card createCard(cardRequest, profile)

Cadastra um cartão

O nome não pode repetir o de outro cartão ativo do mesmo perfil (CARD_NAME_TAKEN).

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { CreateCardRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // CardRequest
    cardRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies CreateCardRequest;

  try {
    const data = await api.createCard(body);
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
| **cardRequest** | [CardRequest](CardRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**Card**](Card.md)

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


## getCard

> Card getCard(id, profile)

Devolve um cartão do perfil ativo

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { GetCardRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetCardRequest;

  try {
    const data = await api.getCard(body);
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

[**Card**](Card.md)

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


## listCards

> Array&lt;Card&gt; listCards(includeArchived, profile)

Lista os cartões do perfil ativo, em ordem alfabética

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { ListCardsRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // boolean (optional)
    includeArchived: true,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies ListCardsRequest;

  try {
    const data = await api.listCards(body);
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

[**Array&lt;Card&gt;**](Card.md)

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


## unarchiveCard

> Card unarchiveCard(id, profile)

Reativa um cartão arquivado

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { UnarchiveCardRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UnarchiveCardRequest;

  try {
    const data = await api.unarchiveCard(body);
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

[**Card**](Card.md)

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


## updateCard

> Card updateCard(id, cardRequest, profile)

Altera um cartão

Mudar fechamento ou vencimento vale só para compras novas ou refeitas; as parcelas já geradas mantêm suas datas.

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { UpdateCardRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // CardRequest
    cardRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UpdateCardRequest;

  try {
    const data = await api.updateCard(body);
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
| **cardRequest** | [CardRequest](CardRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**Card**](Card.md)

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

