package app.spendly.api.card.domain

import io.swagger.v3.oas.annotations.media.Schema

@Schema(description = "Bandeira do cartão")
enum class CardBrand { VISA, MASTERCARD, ELO, AMEX, HIPERCARD, OTHER }
