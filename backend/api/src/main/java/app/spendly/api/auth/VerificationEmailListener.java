package app.spendly.api.auth;

import app.spendly.api.email.EmailMessage;
import app.spendly.api.email.EmailSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.web.util.UriComponentsBuilder;

/** Envia só depois do commit, e uma falha no envio não desfaz o cadastro: o usuário pode pedir reenvio. */
@Component
class VerificationEmailListener {

  private static final Logger log = LoggerFactory.getLogger(VerificationEmailListener.class);

  private final EmailSender emailSender;
  private final AuthProperties properties;

  VerificationEmailListener(EmailSender emailSender, AuthProperties properties) {
    this.emailSender = emailSender;
    this.properties = properties;
  }

  @TransactionalEventListener
  void on(VerificationEmailRequested event) {
    String link = UriComponentsBuilder.fromUri(properties.emailVerificationUrl())
        .queryParam("token", event.token())
        .build()
        .toUriString();
    EmailMessage message = new EmailMessage(
        event.email(),
        "Confirme seu e-mail no Spendly",
        """
        Olá, %s!

        Para confirmar seu e-mail no Spendly, abra o link abaixo:
        %s

        O link vale por %d horas. Se você não criou uma conta, ignore este e-mail.
        """.formatted(event.name(), link, properties.emailVerificationTtl().toHours()));
    try {
      emailSender.send(message);
    } catch (RuntimeException e) {
      log.warn("Falha ao enviar o e-mail de verificação", e);
    }
  }
}
