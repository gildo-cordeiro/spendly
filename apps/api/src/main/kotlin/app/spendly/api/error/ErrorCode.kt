package app.spendly.api.error

import java.net.URI
import org.springframework.http.HttpStatus

enum class ErrorCode(val status: HttpStatus, val title: String, val defaultDetail: String) {
    BAD_REQUEST(HttpStatus.BAD_REQUEST, "Requisição inválida", "A requisição não pôde ser interpretada."),
    VALIDATION_FAILED(HttpStatus.BAD_REQUEST, "Dados inválidos", "Um ou mais campos estão inválidos."),
    UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "Não autenticado", "Faça login para continuar."),
    FORBIDDEN(HttpStatus.FORBIDDEN, "Acesso negado", "Você não tem permissão para esta operação."),
    NOT_FOUND(HttpStatus.NOT_FOUND, "Não encontrado", "O recurso solicitado não existe."),
    METHOD_NOT_ALLOWED(
        HttpStatus.METHOD_NOT_ALLOWED,
        "Método não permitido",
        "Este método HTTP não é aceito neste endereço.",
    ),
    NOT_ACCEPTABLE(
        HttpStatus.NOT_ACCEPTABLE,
        "Formato não suportado",
        "O formato de resposta pedido não é suportado.",
    ),
    CONFLICT(HttpStatus.CONFLICT, "Conflito", "A operação conflita com o estado atual do recurso."),
    PAYLOAD_TOO_LARGE(
        HttpStatus.CONTENT_TOO_LARGE,
        "Requisição muito grande",
        "O corpo da requisição excede o tamanho permitido.",
    ),
    UNSUPPORTED_MEDIA_TYPE(
        HttpStatus.UNSUPPORTED_MEDIA_TYPE,
        "Tipo de conteúdo não suportado",
        "Envie o corpo da requisição em JSON.",
    ),
    TOO_MANY_REQUESTS(HttpStatus.TOO_MANY_REQUESTS, "Muitas requisições", "Aguarde um pouco e tente novamente."),
    EMAIL_ALREADY_REGISTERED(HttpStatus.CONFLICT, "E-mail já cadastrado", "Já existe uma conta com este e-mail."),
    CATEGORY_NAME_TAKEN(
        HttpStatus.CONFLICT,
        "Categoria já existe",
        "Já existe uma categoria ativa com este nome.",
    ),
    CATEGORY_IN_USE(
        HttpStatus.CONFLICT,
        "Categoria em uso",
        "A categoria tem despesas. Arquive-a ou mova as despesas para outra categoria antes de excluir.",
    ),
    INVALID_CATEGORY(
        HttpStatus.BAD_REQUEST,
        "Categoria inválida",
        "A categoria não existe ou está arquivada.",
    ),
    INVALID_PAYER(
        HttpStatus.BAD_REQUEST,
        "Pagador inválido",
        "Quem pagou precisa ser um dos integrantes do casal, e só vale no perfil Casal.",
    ),
    CARD_NAME_TAKEN(
        HttpStatus.CONFLICT,
        "Cartão já existe",
        "Já existe um cartão ativo com este nome.",
    ),
    INVALID_CARD(
        HttpStatus.BAD_REQUEST,
        "Cartão inválido",
        "O cartão não existe, está arquivado ou a forma de pagamento não é crédito.",
    ),
    INVALID_INSTALLMENTS(
        HttpStatus.BAD_REQUEST,
        "Parcelamento inválido",
        "O valor precisa ser de pelo menos 1 centavo por parcela.",
    ),
    EXPENSE_HAS_PAID_INSTALLMENTS(
        HttpStatus.CONFLICT,
        "Despesa com parcelas pagas",
        "Esta despesa já tem parcelas pagas. Marque-as como pendentes antes de mudar valor, data ou parcelas, " +
            "ou de excluir.",
    ),
    INVALID_PERCENTAGES(
        HttpStatus.BAD_REQUEST,
        "Percentuais inválidos",
        "Informe os três percentuais (necessidades, desejos e poupança) somando 100%.",
    ),
    NO_PREVIOUS_PLAN(
        HttpStatus.CONFLICT,
        "Sem planejamento anterior",
        "Não há planejamento de um mês anterior para repetir.",
    ),
    INVALID_PERIOD(
        HttpStatus.BAD_REQUEST,
        "Período inválido",
        "O mês inicial não pode ser depois do final, e o período tem no máximo 24 meses.",
    ),
    INVALID_SCHEDULE_MONTHS(
        HttpStatus.BAD_REQUEST,
        "Quantidade de meses inválida",
        "A agenda de parcelas aceita de 1 a 60 meses.",
    ),
    ALREADY_IN_SHARED_ACCOUNT(
        HttpStatus.CONFLICT,
        "Já participa de uma conta compartilhada",
        "Você já participa de uma conta compartilhada.",
    ),
    SHARED_ACCOUNT_FULL(
        HttpStatus.CONFLICT,
        "Conta compartilhada completa",
        "A conta compartilhada já tem as duas pessoas.",
    ),
    GOAL_ARCHIVED(
        HttpStatus.CONFLICT,
        "Meta arquivada",
        "Esta meta está arquivada. Reative-a para registrar aportes.",
    ),
    GOAL_RESERVE_EXISTS(
        HttpStatus.CONFLICT,
        "Já existe uma reserva de emergência",
        "Este perfil já tem uma reserva de emergência ativa. Só pode haver uma por perfil.",
    ),
    GOAL_INSUFFICIENT_FUNDS(
        HttpStatus.CONFLICT,
        "Saldo insuficiente na meta",
        "O valor da retirada é maior do que o guardado na meta.",
    ),
    GOAL_NOT_RESERVE(
        HttpStatus.BAD_REQUEST,
        "Meta não é a reserva de emergência",
        "O ajuste ao saldo do banco só vale para a reserva de emergência.",
    ),
    GOAL_ADJUSTMENT_DATE_INVALID(
        HttpStatus.BAD_REQUEST,
        "Data do ajuste inválida",
        "A data do ajuste não pode ser futura nem anterior à última movimentação da reserva.",
    ),
    GOAL_CONTRIBUTION_AUTOMATIC(
        HttpStatus.CONFLICT,
        "Rendimento lançado automaticamente",
        "O rendimento do mês foi lançado pelo Spendly. Para corrigir o valor, ajuste ao saldo real do banco.",
    ),
    INCOME_LINKED_TO_GOAL(
        HttpStatus.CONFLICT,
        "Receita ligada a uma meta",
        "Esta receita é o rendimento de uma movimentação da reserva. Remova a movimentação para apagá-la.",
    ),
    GOAL_CONTRIBUTION_KIND_INVALID(
        HttpStatus.BAD_REQUEST,
        "Tipo de movimentação inválido",
        "Só um depósito sem receita ligada pode virar rendimento (e voltar a depósito).",
    ),
    GOAL_TARGET_REQUIRED(
        HttpStatus.BAD_REQUEST,
        "Informe o valor da meta",
        "Ainda não há gastos essenciais para calcular a reserva. Informe o valor da meta.",
    ),
    INVALID_OAUTH_REQUEST(
        HttpStatus.BAD_REQUEST,
        "Pedido de conexão inválido",
        "O pedido de conexão do aplicativo é inválido ou foi alterado.",
    ),
    TOO_MANY_LOGIN_ATTEMPTS(
        HttpStatus.TOO_MANY_REQUESTS,
        "Muitas tentativas de login",
        "Muitas tentativas com senha errada. Aguarde alguns minutos e tente de novo.",
    ),
    INVITATION_TOO_SOON(
        HttpStatus.TOO_MANY_REQUESTS,
        "Convite enviado há pouco",
        "Aguarde um pouco antes de enviar outro convite.",
    ),
    INVALID_INVITATION(
        HttpStatus.BAD_REQUEST,
        "Convite inválido",
        "O convite é inválido, expirou, já foi respondido ou não é para este e-mail.",
    ),
    INVALID_PASSWORD_RESET_TOKEN(
        HttpStatus.BAD_REQUEST,
        "Link de redefinição inválido",
        "O link de redefinição de senha é inválido, expirou ou já foi usado. Peça um novo.",
    ),
    INVALID_VERIFICATION_TOKEN(
        HttpStatus.BAD_REQUEST,
        "Link de verificação inválido",
        "O link de verificação é inválido, expirou ou já foi usado. Peça um novo.",
    ),
    INVALID_CREDENTIALS(HttpStatus.UNAUTHORIZED, "Login inválido", "E-mail ou senha incorretos."),
    INVALID_CURRENT_PASSWORD(
        HttpStatus.BAD_REQUEST,
        "Senha atual incorreta",
        "A senha atual não confere.",
    ),
    INVALID_REFRESH_TOKEN(
        HttpStatus.UNAUTHORIZED,
        "Sessão expirada",
        "Sua sessão expirou ou foi encerrada. Faça login novamente.",
    ),
    INTERNAL_ERROR(
        HttpStatus.INTERNAL_SERVER_ERROR,
        "Erro interno",
        "Ocorreu um erro inesperado. Tente novamente mais tarde.",
    ),
    ;

    val type: URI
        get() = URI.create("urn:spendly:problem:" + name.lowercase().replace('_', '-'))

    companion object {
        internal fun forStatus(status: Int): ErrorCode =
            entries.firstOrNull { it != VALIDATION_FAILED && it.status.value() == status }
                ?: if (status >= 500) INTERNAL_ERROR else BAD_REQUEST
    }
}
