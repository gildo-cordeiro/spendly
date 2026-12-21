package app.spendly.api.sharedaccount.service

import java.util.UUID
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional

@Component
class SharedAccountPurger(private val jdbc: JdbcTemplate) {

    @Transactional
    fun purge(accountId: UUID) {
        delete("delete from expense_installments where expense_id in (select id from expenses where shared_account_id = ?)", accountId)
        delete("delete from expenses where shared_account_id = ?", accountId)
        delete("delete from incomes where shared_account_id = ?", accountId)
        delete(
            "delete from recurring_occurrences where recurring_id in " +
                "(select id from recurring_expenses where shared_account_id = ? " +
                "union select id from recurring_incomes where shared_account_id = ?)",
            accountId,
            accountId,
        )
        delete("delete from recurring_expenses where shared_account_id = ?", accountId)
        delete("delete from recurring_incomes where shared_account_id = ?", accountId)
        delete("delete from goals where shared_account_id = ?", accountId)
        delete("delete from monthly_plans where shared_account_id = ?", accountId)
        delete("delete from cards where shared_account_id = ?", accountId)
        delete("delete from categories where shared_account_id = ?", accountId)
        delete("delete from shared_account_invitations where shared_account_id = ?", accountId)
        delete("delete from shared_accounts where id = ?", accountId)
    }

    private fun delete(sql: String, vararg ids: UUID) {
        jdbc.update(sql, *ids)
    }
}
