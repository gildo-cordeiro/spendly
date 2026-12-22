package app.spendly.api.mcp

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.web.ExpenseRequest
import jakarta.validation.Validator

internal fun <T : Any> T.validated(validator: Validator): T {
    val violations = validator.validate(this)
    if (violations.isNotEmpty()) {
        val detail = violations.joinToString("; ") { "${it.propertyPath}: ${it.message}" }
        throw ApiException(ErrorCode.VALIDATION_FAILED, detail)
    }
    return this
}

internal fun ExpenseInput.toValidRequest(validator: Validator): ExpenseRequest = toRequest().validated(validator)
