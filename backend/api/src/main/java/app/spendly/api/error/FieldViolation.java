package app.spendly.api.error;

public record FieldViolation(String field, String message) {}
