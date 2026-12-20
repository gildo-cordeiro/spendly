package app.spendly.api.auth.web

import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.reflect.KClass

@Target(AnnotationTarget.FIELD)
@Retention(AnnotationRetention.RUNTIME)
@Constraint(validatedBy = [PasswordValidator::class])
annotation class Password(
    val message: String = "deve ter de 8 a 72 caracteres (acentos contam em dobro)",
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [],
) {
    companion object {
        const val MIN_LENGTH = 8
        const val MAX_BYTES = 72
    }
}

internal fun String.fitsBcrypt(): Boolean = toByteArray().size <= Password.MAX_BYTES

class PasswordValidator : ConstraintValidator<Password, String> {

    override fun isValid(value: String?, context: ConstraintValidatorContext): Boolean =
        value == null || (value.codePointCount(0, value.length) >= Password.MIN_LENGTH && value.fitsBcrypt())
}
