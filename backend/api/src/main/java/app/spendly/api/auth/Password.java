package app.spendly.api.auth;

import jakarta.validation.Constraint;
import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;
import jakarta.validation.Payload;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.nio.charset.StandardCharsets;

/** O BCrypt ignora o que passa de 72 bytes, então o limite é em bytes UTF-8, não em caracteres. */
@Target({ElementType.FIELD, ElementType.PARAMETER, ElementType.RECORD_COMPONENT})
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = Password.Validator.class)
@interface Password {

  int MIN_LENGTH = 8;
  int MAX_BYTES = 72;

  String message() default "deve ter de 8 a 72 caracteres (acentos contam em dobro)";

  Class<?>[] groups() default {};

  Class<? extends Payload>[] payload() default {};

  class Validator implements ConstraintValidator<Password, String> {

    @Override
    public boolean isValid(String value, ConstraintValidatorContext context) {
      return value == null
          || (value.codePointCount(0, value.length()) >= MIN_LENGTH
              && value.getBytes(StandardCharsets.UTF_8).length <= MAX_BYTES);
    }
  }
}
