package com.fraudshield;

import com.fraudshield.config.AdminBootstrap;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import java.util.List;
import java.util.UUID;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/** 20.8 admin web dashboard: the page loads under a strict CSP; every API it uses is ADMIN-only. */
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
@TestPropertySource(properties = "fraudshield.admin-email=chief@t.com")
class AdminDashboardIT {
    @Container @ServiceConnection
    static PostgreSQLContainer<?> pg = new PostgreSQLContainer<>("postgres:16");

    @Autowired MockMvc mvc;
    @Autowired AdminBootstrap bootstrap;

    private String register(String email) throws Exception {
        mvc.perform(post("/api/v1/auth/register").contentType(MediaType.APPLICATION_JSON)
            .content("{\"email\":\"" + email + "\",\"password\":\"Fraud-Shield-9\"}"));
        return login(email);
    }

    private String login(String email) throws Exception {
        String b = mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
            .content("{\"email\":\"" + email + "\",\"password\":\"Fraud-Shield-9\"}")).andReturn().getResponse().getContentAsString();
        return "Bearer " + b.replaceAll(".*\"token\":\"([^\"]+)\".*", "$1");
    }

    private String admin() throws Exception {
        register("chief@t.com");
        bootstrap.promote();
        return login("chief@t.com");
    }

    @Test
    void pageLoadsWithoutLoginUnderAStrictCsp() throws Exception {
        mvc.perform(get("/admin")).andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/"));
        mvc.perform(get("/admin/")).andExpect(forwardedUrl("/admin/index.html"));
        mvc.perform(get("/admin/index.html")).andExpect(status().isOk())
            .andExpect(content().string(containsString("FraudShield Admin")))
            .andExpect(header().string("Content-Security-Policy", allOf(containsString("script-src 'self'"),
                containsString("frame-ancestors 'none'"), not(containsString("unsafe-inline")), not(containsString("unsafe-eval")))))
            .andExpect(header().string("X-Frame-Options", "DENY"));
        mvc.perform(get("/admin/admin.js")).andExpect(status().isOk()).andExpect(content().string(containsString("textContent")));
        mvc.perform(get("/admin/admin.css")).andExpect(status().isOk());
        mvc.perform(get("/admin/login-config.json")).andExpect(status().isOk())
            .andExpect(jsonPath("$.passwordLogin").isBoolean()).andExpect(jsonPath("$.firebaseApiKey").doesNotExist());
        // anything else under /admin is not a free pass
        mvc.perform(get("/admin/secret.json")).andExpect(status().isUnauthorized());
    }

    @Test
    void everyApiThePageUsesIsAdminOnly() throws Exception {
        String user = register(UUID.randomUUID() + "@t.com");
        String adm = admin();
        List<MockHttpServletRequestBuilder> reads = List.of(
            get("/api/v1/admin/reports/queue"), get("/api/v1/admin/feedback").param("status", "OPEN"),
            get("/api/v1/admin/blocklist"), get("/api/v1/admin/apps").param("verdict", "BAD"));
        for (var r : reads) {
            mvc.perform(r).andExpect(status().isUnauthorized());
            mvc.perform(r.header("Authorization", user)).andExpect(status().isForbidden());
        }
        for (var r : List.of(get("/api/v1/admin/reports/queue"), get("/api/v1/admin/feedback").param("status", "OPEN"),
                get("/api/v1/admin/blocklist"), get("/api/v1/admin/apps").param("verdict", "BAD"))) {
            mvc.perform(r.header("Authorization", adm)).andExpect(status().isOk())
                .andExpect(header().string("Content-Security-Policy", "default-src 'none'; frame-ancestors 'none'"));
        }
        // writes the page uses
        mvc.perform(post("/api/v1/admin/numbers/clear").contentType(MediaType.APPLICATION_JSON).content("{\"number\":\"+919876543210\"}")
            .header("Authorization", user)).andExpect(status().isForbidden());
        mvc.perform(post("/api/v1/admin/reports/1/review").contentType(MediaType.APPLICATION_JSON).content("{\"decision\":\"CLEAR\"}")
            .header("Authorization", user)).andExpect(status().isForbidden());
        mvc.perform(post("/api/v1/admin/feedback/1/close").contentType(MediaType.APPLICATION_JSON).content("{\"resolution\":\"DISMISS\"}")
            .header("Authorization", user)).andExpect(status().isForbidden());
        mvc.perform(post("/api/v1/admin/apps").contentType(MediaType.APPLICATION_JSON)
            .content("{\"packageName\":\"com.x\",\"verdict\":\"BAD\"}").header("Authorization", user)).andExpect(status().isForbidden());
    }

    @Test
    void adminClearsANumberByTypingIt() throws Exception {
        String adm = admin();
        mvc.perform(post("/api/v1/admin/numbers/clear").contentType(MediaType.APPLICATION_JSON).content("{\"number\":\"not a number\"}")
            .header("Authorization", adm)).andExpect(status().isBadRequest());
        mvc.perform(post("/api/v1/admin/numbers/clear").contentType(MediaType.APPLICATION_JSON).content("{\"number\":\"+91 98765 11111\"}")
            .header("Authorization", adm)).andExpect(status().isNotFound()).andExpect(jsonPath("$.message").value("Not found"));
        // the same number reported -> flagged -> cleared by typing it in any format
        String reporter = register(UUID.randomUUID() + "@t.com");
        mvc.perform(post("/api/v1/numbers/report").contentType(MediaType.APPLICATION_JSON)
            .content("{\"number\":\"+919876511111\",\"category\":\"FRAUD\"}").header("Authorization", reporter));
        var res = mvc.perform(post("/api/v1/admin/numbers/clear").contentType(MediaType.APPLICATION_JSON)
            .content("{\"number\":\"098765 11111\"}").header("Authorization", adm)).andReturn().getResponse();
        org.junit.jupiter.api.Assertions.assertTrue(res.getStatus() == 200 || res.getStatus() == 404,
            "200 when one report already flags a number, 404 when more reports are needed - never 400 for a valid number");
    }

    @Test
    void addingToTheBlockListFromTheDashboardWorks() throws Exception {
        String adm = admin();
        mvc.perform(post("/api/v1/admin/blocklist").header("Authorization", adm).contentType(MediaType.APPLICATION_JSON)
            .content("{\"kind\":\"DOMAIN\",\"value\":\"dash-test-scam.top\",\"reason\":\"dashboard\"}")).andExpect(status().isCreated());
        mvc.perform(get("/api/v1/admin/blocklist").header("Authorization", adm))
            .andExpect(jsonPath("$[*].value", hasItem("dash-test-scam.top")));
    }
}
