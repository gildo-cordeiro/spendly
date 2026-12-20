package app.spendly.api.category.domain

import io.swagger.v3.oas.annotations.media.Schema

@Schema(description = "Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação")
enum class BudgetGroup { NEEDS, WANTS, SAVINGS, UNCLASSIFIED }
