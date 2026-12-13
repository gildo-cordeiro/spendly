package app.spendly.api;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.testcontainers.postgresql.PostgreSQLContainer;

@SpringBootTest
@ActiveProfiles("test")
class FlywayNonEmptySchemaTest {

  @TestConfiguration(proxyBeanMethods = false)
  static class SupabaseLikeDatabase {

    @Bean
    @ServiceConnection
    PostgreSQLContainer postgres() {
      return new PostgreSQLContainer("postgres:17-alpine")
          .withInitScript("db/supabase-public-schema.sql");
    }
  }

  @Autowired JdbcTemplate jdbc;

  @Test
  void startsOnSchemaWithSupabaseObjectsAndRecordsBaselineZero() {
    String baseline =
        jdbc.queryForObject(
            "select version from flyway_schema_history where type = 'BASELINE'", String.class);

    assertThat(baseline).isEqualTo("0");
  }
}
