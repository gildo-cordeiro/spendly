package app.spendly.api.category.service

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.domain.CategoryKind

internal val DEFAULT_CATEGORIES = listOf(
    CategoryDetails("Moradia", "#5275D8", "home", BudgetGroup.NEEDS),
    CategoryDetails("Alimentação", "#2E9E6B", "shopping_cart", BudgetGroup.NEEDS),
    CategoryDetails("Transporte", "#3A8FB7", "directions_car", BudgetGroup.NEEDS),
    CategoryDetails("Saúde", "#D9534F", "medical_services", BudgetGroup.NEEDS),
    CategoryDetails("Educação", "#6C5CE7", "school", BudgetGroup.NEEDS),
    CategoryDetails("Lazer", "#A995E8", "sports_esports", BudgetGroup.WANTS),
    CategoryDetails("Restaurantes", "#E67E22", "restaurant", BudgetGroup.WANTS),
    CategoryDetails("Compras pessoais", "#D46BA3", "shopping_bag", BudgetGroup.WANTS),
    CategoryDetails("Assinaturas", "#8E6CC9", "subscriptions", BudgetGroup.WANTS),
    CategoryDetails("Viagens", "#1FA2A6", "flight", BudgetGroup.WANTS),
    CategoryDetails("Reserva de emergência", "#C9A227", "savings", BudgetGroup.SAVINGS),
    CategoryDetails("Investimentos", "#4CAF50", "trending_up", BudgetGroup.SAVINGS),
    CategoryDetails("Outros", "#7A8199", "category", BudgetGroup.UNCLASSIFIED),
)

internal val DEFAULT_INCOME_CATEGORIES = listOf(
    CategoryDetails("Salário", "#2E9E6B", "payments", BudgetGroup.UNCLASSIFIED, CategoryKind.INCOME),
    CategoryDetails("Extra", "#3A8FB7", "add_card", BudgetGroup.UNCLASSIFIED, CategoryKind.INCOME),
    CategoryDetails("Rendimento", "#C9A227", "trending_up", BudgetGroup.UNCLASSIFIED, CategoryKind.INCOME),
)
