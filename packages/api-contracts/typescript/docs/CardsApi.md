# CardsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**archiveCard**](CardsApi.md#archivecard) | **POST** /v1/cards/{id}/archive | Arquiva o cartão |
| [**createCard**](CardsApi.md#createcard) | **POST** /v1/cards | Cadastra um cartão |
| [**getCard**](CardsApi.md#getcard) | **GET** /v1/cards/{id} | Devolve um cartão do perfil ativo |
| [**getCardInvoice**](CardsApi.md#getcardinvoice) | **GET** /v1/cards/{id}/invoices/{month} | Devolve a fatura de um cartão em um mês, com as compras |
| [**listCardInvoices**](CardsApi.md#listcardinvoices) | **GET** /v1/cards/invoices | Lista as faturas dos cartões ativos do perfil ativo |
| [**listCards**](CardsApi.md#listcards) | **GET** /v1/cards | Lista os cartões do perfil ativo, em ordem alfabética |
| [**payCardInvoice**](CardsApi.md#paycardinvoice) | **POST** /v1/cards/{id}/invoices/{month}/pay | Marca como pagas as parcelas do cartão que vencem no mês da fatura |
| [**unarchiveCard**](CardsApi.md#unarchivecard) | **POST** /v1/cards/{id}/unarchive | Reativa um cartão arquivado |
| [**unpayCardInvoice**](CardsApi.md#unpaycardinvoice) | **POST** /v1/cards/{id}/invoices/{month}/unpay | Desfaz o pagamento da fatura do mês |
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


## getCardInvoice

> CardInvoiceDetail getCardInvoice(id, month, profile)

Devolve a fatura de um cartão em um mês, com as compras

A fatura é identificada pelo mês de vencimento (AAAA-MM) e vale para qualquer mês, também sem compras. Cada compra traz a parcela que cai nela. Cartão arquivado também responde.

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { GetCardInvoiceRequest } from '@spendly/api-client';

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
    // string
    month: 2026-12,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetCardInvoiceRequest;

  try {
    const data = await api.getCardInvoice(body);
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
| **month** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**CardInvoiceDetail**](CardInvoiceDetail.md)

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


## listCardInvoices

> Array&lt;CardInvoiceSummary&gt; listCardInvoices(profile)

Lista as faturas dos cartões ativos do perfil ativo

Traz as faturas com vencimento até o próximo vencimento de cada cartão que ainda têm parcela pendente (as atrasadas inclusive) e as pagas desde o mês passado, para poder desfazer. O mês da fatura é o do vencimento das parcelas; o valor é a soma delas. Ordem: cartão e mês.

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { ListCardInvoicesRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new CardsApi(config);

  const body = {
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies ListCardInvoicesRequest;

  try {
    const data = await api.listCardInvoices(body);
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
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**Array&lt;CardInvoiceSummary&gt;**](CardInvoiceSummary.md)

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


## payCardInvoice

> CardInvoice payCardInvoice(id, month, profile)

Marca como pagas as parcelas do cartão que vencem no mês da fatura

A fatura é identificada pelo mês de vencimento (AAAA-MM). Parcelas que já estavam pagas ficam como estão; installmentCount é quantas parcelas passaram a pagas (0 se nenhuma).

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { PayCardInvoiceRequest } from '@spendly/api-client';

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
    // string
    month: 2026-12,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies PayCardInvoiceRequest;

  try {
    const data = await api.payCardInvoice(body);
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
| **month** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**CardInvoice**](CardInvoice.md)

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


## unpayCardInvoice

> CardInvoice unpayCardInvoice(id, month, profile)

Desfaz o pagamento da fatura do mês

Volta para pendente só as parcelas que o pagamento da fatura marcou; as que já estavam pagas antes continuam pagas. installmentCount é quantas voltaram a pendentes.

### Example

```ts
import {
  Configuration,
  CardsApi,
} from '@spendly/api-client';
import type { UnpayCardInvoiceRequest } from '@spendly/api-client';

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
    // string
    month: 2026-12,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UnpayCardInvoiceRequest;

  try {
    const data = await api.unpayCardInvoice(body);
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
| **month** | `string` |  | [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**CardInvoice**](CardInvoice.md)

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

