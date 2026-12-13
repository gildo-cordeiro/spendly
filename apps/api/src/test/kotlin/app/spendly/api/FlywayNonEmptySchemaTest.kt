package app.spendly.api

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.boot.testcontainers.service.connection.ServiceConnection
import org.springframework.context.annotation.Bean
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForObject
import org.springframework.test.context.ActiveProfiles
import org.testcontainers.postgresql.PostgreSQLContainer

@SpringBootTest
@ActiveProfiles("test")
class FlywayNonEmptySchemaTest(@Autowired private val jdbc: JdbcTemplate) {

    @TestConfiguration(proxyBeanMethods = false)
    class SupabaseLikeDatabase {

        @Bean
        @ServiceConnection
        fun postgres(): PostgreSQLContainer =
            PostgreSQLContainer("postgres:17-alpine").withInitScript("db/supabase-public-schema.sql")
    }

    @Test
    fun `starts on a schema with Supabase objects and records baseline zero`() {
        val baseline = jdbc.queryForObject<String>("select version from flyway_schema_history where type = 'BASELINE'")

        assertThat(baseline).isEqualTo("0")
    }
}
