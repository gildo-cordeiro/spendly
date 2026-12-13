package app.spendly.api.email;

public interface EmailSender {

  void send(EmailMessage message);
}
