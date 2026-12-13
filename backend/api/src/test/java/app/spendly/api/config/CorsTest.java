package app.spendly.api.config;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import app.spendly.api.TestcontainersConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig.class)
class CorsTest {

  private static final String WEB_ORIGIN = "https://spendly-web.pages.dev";

  @Autowired MockMvc mvc;

  @Test
  void preflightFromWebOriginIsAllowed() throws Exception {
    mvc.perform(options("/v1/qualquer-coisa")
            .header(HttpHeaders.ORIGIN, WEB_ORIGIN)
            .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST")
            .header(HttpHeaders.ACCESS_CONTROL_REQUEST_HEADERS, "Authorization, Content-Type"))
        .andExpect(status().isOk())
        .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, WEB_ORIGIN))
        .andExpect(header().doesNotExist(HttpHeaders.ACCESS_CONTROL_ALLOW_CREDENTIALS));
  }

  @Test
  void simpleRequestFromLocalWebIsAllowed() throws Exception {
    mvc.perform(get("/health").header(HttpHeaders.ORIGIN, "http://localhost:5173"))
        .andExpect(status().isOk())
        .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, "http://localhost:5173"));
  }

  @Test
  void preflightFromUnknownOriginIsRejected() throws Exception {
    mvc.perform(options("/v1/qualquer-coisa")
            .header(HttpHeaders.ORIGIN, "https://site-malicioso.example")
            .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST"))
        .andExpect(status().isForbidden())
        .andExpect(header().doesNotExist(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN));
  }

  @Test
  void requestFromUnknownOriginIsRejected() throws Exception {
    mvc.perform(get("/health").header(HttpHeaders.ORIGIN, "https://site-malicioso.example"))
        .andExpect(status().isForbidden());
  }
}
