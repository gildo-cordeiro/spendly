package app.spendly.api.expense.domain

import io.swagger.v3.oas.annotations.media.Schema

@Schema(description = "Forma de pagamento: crédito, débito, PIX, dinheiro ou outros")
enum class PaymentMethod { CREDIT, DEBIT, PIX, CASH, OTHER }
