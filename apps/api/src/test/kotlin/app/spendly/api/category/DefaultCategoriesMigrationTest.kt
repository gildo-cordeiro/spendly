package app.spendly.api.category

import app.spendly.api.TestcontainersConfig
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.service.DEFAULT_CATEGORIES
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
class DefaultCategoriesMigrationTest(@Autowired private val dataSource: DataSource) {

    @Test
    fun `V3 cria as categorias iniciais para quem ja estava cadastrado`() {
        val schema = "backfill_v3"
        val jdbc = JdbcTemplate(dataSource)
        jdbc.execute("drop schema if exists $schema cascade")
        val flyway = { target: String ->
            Flyway.configure().dataSource(dataSource).schemas(schema).target(target)
                .locations("classpath:db/migration").load()
        }
        flyway("2").migrate()
        val userId = UUID.randomUUID()
        jdbc.update(
            """
            insert into $schema.users (id, name, email, password_hash, created_at, updated_at)
            values (?, 'Antigo', 'antigo@example.com', 'hash', now(), now())
            """,
            userId,
        )

        flyway("3").migrate()

        val rows = jdbc.queryForList(
            "select name, color, icon, budget_group from $schema.categories where user_id = ?",
            userId,
        ).map {
            CategoryDetails(
                it["name"] as String,
                it["color"] as String,
                it["icon"] as String,
                BudgetGroup.valueOf(it["budget_group"] as String),
            )
        }
        assertThat(rows).containsExactlyInAnyOrderElementsOf(DEFAULT_CATEGORIES)
        jdbc.execute("drop schema $schema cascade")
    }

    @Test
    fun `V19 cria categorias de receita uma vez por perfil, mesmo com dois autores na conta compartilhada`() {
        val schema = "backfill_v19"
        val jdbc = JdbcTemplate(dataSource)
        jdbc.execute("drop schema if exists $schema cascade")
        val flyway = { target: String ->
            Flyway.configure().dataSource(dataSource).schemas(schema).target(target)
                .locations("classpath:db/migration").load()
        }
        flyway("17").migrate()
        val first = UUID.randomUUID()
        val second = UUID.randomUUID()
        val account = UUID.randomUUID()
        listOf(first, second).forEachIndexed { index, id ->
            jdbc.update(
                "insert into $schema.users (id, name, email, password_hash, created_at, updated_at) " +
                    "values (?, 'U', ?, 'hash', now(), now())",
                id,
                "u$index@example.com",
            )
        }
        jdbc.update("insert into $schema.shared_accounts (id, name, created_by, created_at) values (?, 'Casa', ?, now())", account, first)
        listOf(first, second).forEachIndexed { index, id ->
            jdbc.update(
                "insert into $schema.categories (id, user_id, shared_account_id, name, color, icon, budget_group, " +
                    "created_at, updated_at) values (?, ?, ?, ?, '#112233', 'home', 'NEEDS', now(), now())",
                UUID.randomUUID(),
                id,
                account,
                "Casal $index",
            )
        }

        flyway("19").migrate()

        val shared = jdbc.queryForList(
            "select name from $schema.categories where shared_account_id = ? and kind = 'INCOME'",
            String::class.java,
            account,
        )
        val personal = jdbc.queryForList(
            "select name from $schema.categories where user_id = ? and shared_account_id is null and kind = 'INCOME'",
            String::class.java,
            second,
        )
        assertThat(shared).containsExactlyInAnyOrder("Salário", "Extra", "Rendimento")
        assertThat(personal).containsExactlyInAnyOrder("Salário", "Extra", "Rendimento")
        jdbc.execute("drop schema $schema cascade")
    }
}
