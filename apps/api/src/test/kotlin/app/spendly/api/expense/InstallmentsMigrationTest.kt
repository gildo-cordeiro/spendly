package app.spendly.api.expense

import app.spendly.api.TestcontainersConfig
import app.spendly.api.expense.service.InstallmentPlan
import app.spendly.api.expense.service.PlannedInstallment
import java.time.LocalDate
import java.util.UUID
import javax.sql.DataSource
import org.assertj.core.api.Assertions.assertThat
import org.flywaydb.core.Flyway
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Import
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ActiveProfiles

@SpringBootTest
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class InstallmentsMigrationTest(@Autowired private val dataSource: DataSource) {

    @Test
    fun `V5 gera as parcelas das despesas que ja existiam com a mesma regra da API`() {
        val schema = "backfill_v5"
        val jdbc = JdbcTemplate(dataSource)
        jdbc.execute("drop schema if exists $schema cascade")
        val flyway = { target: String ->
            Flyway.configure().dataSource(dataSource).schemas(schema).target(target)
                .locations("classpath:db/migration").load()
        }
        flyway("4").migrate()
        val userId = UUID.randomUUID()
        jdbc.update(
            """
            insert into $schema.users (id, name, email, password_hash, created_at, updated_at)
            values (?, 'Antigo', 'antigo@example.com', 'hash', now(), now())
            """,
            userId,
        )
        val categoryId = UUID.randomUUID()
        jdbc.update(
            """
            insert into $schema.categories (id, user_id, name, color, icon, budget_group, created_at, updated_at)
            values (?, ?, 'Lazer', '#A995E8', 'sports_esports', 'WANTS', now(), now())
            """,
            categoryId,
            userId,
        )
        val parcelada = insertExpense(jdbc, schema, userId, categoryId, 10000, "2027-01-31", 3)
        val aVista = insertExpense(jdbc, schema, userId, categoryId, 1999, "2026-12-10", 1)

        flyway("5").migrate()

        val expected = InstallmentPlan.of(10000, 3, LocalDate.parse("2027-01-31")) +
            InstallmentPlan.of(1999, 1, LocalDate.parse("2026-12-10"))
        val rows = jdbc.queryForList(
            """
            select number, amount_cents, due_date from $schema.expense_installments
            where expense_id in (?, ?) order by expense_id = ? desc, number
            """,
            parcelada,
            aVista,
            parcelada,
        ).map {
            PlannedInstallment(
                (it["number"] as Number).toInt(),
                (it["amount_cents"] as Number).toLong(),
                (it["due_date"] as java.sql.Date).toLocalDate(),
            )
        }
        assertThat(rows).containsExactlyElementsOf(expected)
        jdbc.execute("drop schema $schema cascade")
    }

    private fun insertExpense(
        jdbc: JdbcTemplate,
        schema: String,
        userId: UUID,
        categoryId: UUID,
        amountCents: Long,
        date: String,
        installments: Int,
    ): UUID {
        val id = UUID.randomUUID()
        jdbc.update(
            """
            insert into $schema.expenses (id, registered_by, category_id, description, amount_cents, payment_method,
              expense_date, installment_count, scope, created_at, updated_at)
            values (?, ?, ?, 'Compra', ?, 'CREDIT', ?::date, ?, 'PERSONAL', now(), now())
            """,
            id, userId, categoryId, amountCents, date, installments,
        )
        return id
    }
}
