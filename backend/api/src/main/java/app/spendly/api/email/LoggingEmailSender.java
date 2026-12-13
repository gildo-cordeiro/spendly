package app.spendly.api.email;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Substituto do envio real até a integração com o Brevo (issue #15). O corpo só vai para o log
 * quando {@code spendly.email.log-body} está ligado (perfil local), porque carrega tokens.
 */
@Component
public class LoggingEmailSender implements EmailSender {

  private static final Logger log = LoggerFactory.getLogger(LoggingEmailSender.class);

  private final boolean logBody;

  public LoggingEmailSender(@Value("${spendly.email.log-body:false}") boolean logBody) {
    this.logBody = logBody;
  }

  @Override
  public void send(EmailMessage message) {
    if (logBody) {
      log.info("E-mail não enviado (sem provedor) para {}: {}\n{}", message.to(), message.subject(), message.textBody());
    } else {
      log.info("E-mail não enviado (sem provedor): {}", message.subject());
    }
  }
}
