package app.spendly.api.category.domain

import io.swagger.v3.oas.annotations.media.Schema

@Schema(description = "Tipo da categoria: de despesas ou de receitas")
enum class CategoryKind { EXPENSE, INCOME }
