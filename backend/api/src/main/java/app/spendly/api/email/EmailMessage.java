package app.spendly.api.email;

public record EmailMessage(String to, String subject, String textBody) {}
