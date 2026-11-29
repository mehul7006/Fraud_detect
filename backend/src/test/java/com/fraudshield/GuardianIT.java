package com.fraudshield;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import java.net.InetSocketAddress;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyPairGenerator;
import java.util.*;
import java.util.concurrent.CopyOnWriteArrayList;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** 19.2: guardian invite / accept / remove, and the who-and-when-only push on a CRITICAL threat (fake Firebase). */
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
class GuardianIT {
    @Container
    @ServiceConnection
    static PostgreSQLContainer<?> pg = new PostgreSQLContainer<>("postgres:16");

    static final HttpServer FAKE;
    static final List<JsonNode> messages = new CopyOnWriteArrayList<>();
    static Path creds;

    static {
        try {
            KeyPairGenerator g = KeyPairGenerator.getInstance("RSA"); g.initialize(2048); var keys = g.generateKeyPair();
            FAKE = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
            FAKE.createContext("/token", ex -> {
                ex.getRequestBody().readAllBytes();
                byte[] b = "{\"access_token\":\"fake-access\",\"expires_in\":3600}".getBytes();
                ex.sendResponseHeaders(200, b.length); ex.getResponseBody().write(b); ex.close();
            });
            FAKE.createContext("/v1/projects/test-proj/messages:send", ex -> {
                messages.add(new ObjectMapper().readTree(ex.getRequestBody()));
                byte[] b = "{\"name\":\"x\"}".getBytes();
                ex.sendResponseHeaders(200, b.length); ex.getResponseBody().write(b); ex.close();
            });
            FAKE.start();
            String pem = "-----BEGIN PRIVATE KEY-----\n" + Base64.getMimeEncoder().encodeToString(keys.getPrivate().getEncoded())
                    + "\n-----END PRIVATE KEY-----\n";
            creds = Files.createTempFile("fcm", ".json");
            Files.writeString(creds, new ObjectMapper().writeValueAsString(Map.of("type", "service_account", "project_id", "test-proj",
                    "client_email", "push@test-proj.iam.gserviceaccount.com", "private_key", pem,
                    "token_uri", "http://127.0.0.1:" + FAKE.getAddress().getPort() + "/token")));
        } catch (Exception e) { throw new IllegalStateException(e); }
    }

    @DynamicPropertySource
    static void props(DynamicPropertyRegistry r) {
        r.add("fraudshield.push.credentials-file", () -> creds.toString());
        r.add("fraudshield.push.fcm-base", () -> "http://127.0.0.1:" + FAKE.getAddress().getPort());
    }

    @AfterAll static void stop() { FAKE.stop(0); }
    @BeforeEach void clear() { messages.clear(); }

    @Autowired MockMvc mvc;
    @Autowired JdbcTemplate db;
    final ObjectMapper om = new ObjectMapper();

    private String user(String push) throws Exception {
        String body = mvc.perform(post("/api/v1/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\":\"" + UUID.randomUUID() + "@t.com\",\"password\":\"Fraud-Shield-9\"}")).andReturn().getResponse().getContentAsString();
        String t = om.readTree(body).get("token").asText();
        mvc.perform(post("/api/v1/devices").header("Authorization", "Bearer " + t).contentType(MediaType.APPLICATION_JSON)
                .content("{\"deviceId\":\"" + UUID.randomUUID() + "\",\"model\":\"Phone\",\"fingerprint\":\"fp\",\"simHash\":\"s\",\"playProtectOn\":true,\"pushToken\":\"" + push + "\"}"))
                .andExpect(status().isOk());
        return t;
    }

    private JsonNode call(org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder b, String t, String json, int expect) throws Exception {
        var r = mvc.perform(b.header("Authorization", "Bearer " + t).contentType(MediaType.APPLICATION_JSON).content(json == null ? "" : json))
                .andExpect(status().is(expect)).andReturn().getResponse().getContentAsString();
        return r.isBlank() ? null : om.readTree(r);
    }

    private String invite(String t, String name) throws Exception {
        return call(post("/api/v1/guardians/invite"), t, "{\"name\":\"" + name + "\"}", 201).get("code").asText();
    }

    private void critical(String t, int expect) throws Exception {
        call(post("/api/v1/threats"), t, "{\"type\":\"CALL_FORWARDING\",\"severity\":\"CRITICAL\",\"title\":\"Calls are being forwarded to +919876543210\",\"sourceApp\":\"phone\"}", expect);
    }

    private void waitFor(int n) throws InterruptedException { for (int i = 0; i < 100 && messages.size() < n; i++) Thread.sleep(50); }

    @Test
    void inviteAcceptAndAWhoAndWhenOnlyAlertToTheGuardian() throws Exception {
        String parent = user("token-parent"), son = user("token-son");
        String code = invite(parent, "Papa");
        assertTrue(code.matches("[A-HJ-NP-Z2-9]{8}"), code);
        JsonNode link = call(post("/api/v1/guardians/accept"), son, "{\"code\":\"" + code.toLowerCase().substring(0, 4) + "-" + code.substring(4) + "\"}", 200);
        assertEquals("Papa", link.get("name").asText(), "typed in lower case with a dash: still accepted");
        waitFor(1);
        assertEquals("token-parent", messages.get(0).at("/message/token").asText(), "the protected person is told a guardian was linked");
        assertEquals("GUARDIAN_LINKED", messages.get(0).at("/message/data/type").asText());
        messages.clear();
        assertEquals("Guardian 1", call(get("/api/v1/guardians"), parent, null, 200).at("/myGuardians/0/name").asText());
        assertEquals("Papa", call(get("/api/v1/guardians"), son, null, 200).at("/iProtect/0/name").asText());
        call(post("/api/v1/guardians/accept"), son, "{\"code\":\"" + code + "\"}", 404); // one-time code

        critical(parent, 201);
        waitFor(1);
        Thread.sleep(300);
        assertEquals(1, messages.size(), "only the guardian; the parent's own phone already alerted: " + messages);
        JsonNode m = messages.get(0).get("message");
        assertEquals("token-son", m.at("/token").asText());
        assertEquals("GUARDIAN_ALERT", m.at("/data/type").asText());
        assertTrue(m.at("/notification/body").asText().startsWith("FraudShield stopped a scam on Papa's phone at "));
        String all = messages.toString();
        assertFalse(all.contains("9876543210") || all.contains("forwarded") || all.contains("@t.com"), "no scam content / personal data: " + all);

        critical(parent, 200); // same minute: no second push (and CALL_FORWARDING is one-open-at-a-time anyway)
        call(post("/api/v1/threats"), parent, "{\"type\":\"MALICIOUS_LINK\",\"severity\":\"CRITICAL\",\"title\":\"x\",\"sourceApp\":\"phone\"}", 201);
        Thread.sleep(500);
        assertEquals(1, messages.size(), "one push per burst: the same moment does not push twice");
    }

    @Test
    void aLaterCriticalUpgradesTheOpenSimSwapAndAlertsTheGuardian() throws Exception {
        String parent = user("tp2"), son = user("ts2");
        call(post("/api/v1/guardians/accept"), son, "{\"code\":\"" + invite(parent, "Maa") + "\"}", 200);
        waitFor(1); messages.clear(); // the "guardian linked" notice
        call(post("/api/v1/threats"), parent, "{\"type\":\"SIM_SWAP\",\"severity\":\"HIGH\",\"title\":\"No network 30 min\",\"sourceApp\":\"phone\"}", 201);
        Thread.sleep(300);
        assertEquals(0, messages.size(), "HIGH: no guardian push");
        JsonNode up = call(post("/api/v1/threats"), parent, "{\"type\":\"SIM_SWAP\",\"severity\":\"CRITICAL\",\"title\":\"Your SIM changed\",\"sourceApp\":\"phone\"}", 200);
        assertEquals("CRITICAL", up.get("severity").asText(), "the open threat is upgraded, not swallowed");
        assertEquals("Your SIM changed", up.get("title").asText());
        assertEquals(1, db.queryForObject("select count(*) from threat_events t join users u on u.id = t.user_id "
                + "where t.type = 'SIM_SWAP' and t.status = 'OPEN' and t.id = ?", Integer.class, up.get("id").asLong()));
        waitFor(1);
        assertEquals(1, messages.size(), "the upgrade to CRITICAL alerts the guardian");
    }

    @Test
    void wrongCodesOwnCodeLimitAndRemoval() throws Exception {
        String a = user("ta"), b = user("tb");
        call(post("/api/v1/guardians/accept"), b, "{\"code\":\"ZZZZZZZZ\"}", 404);
        String own = invite(a, "Me");
        call(post("/api/v1/guardians/accept"), a, "{\"code\":\"" + own + "\"}", 400);
        db.update("update guardian_invites set expires_at = now() - interval '1 minute' where code = ?", own);
        call(post("/api/v1/guardians/accept"), b, "{\"code\":\"" + own + "\"}", 404); // expired

        for (int i = 0; i < 3; i++) call(post("/api/v1/guardians/accept"), user("g" + i), "{\"code\":\"" + invite(a, "Ma") + "\"}", 200);
        call(post("/api/v1/guardians/invite"), a, "{\"name\":\"Ma\"}", 409); // max 3
        call(post("/api/v1/guardians/invite"), a, "{\"name\":\"\"}", 400);

        long linkId = call(get("/api/v1/guardians"), a, null, 200).at("/myGuardians/0/id").asLong();
        call(delete("/api/v1/guardians/" + linkId), b, null, 404); // not part of this link
        call(delete("/api/v1/guardians/" + linkId), a, null, 204);
        assertEquals(2, call(get("/api/v1/guardians"), a, null, 200).get("myGuardians").size());
        mvc.perform(get("/api/v1/guardians")).andExpect(status().isUnauthorized());
    }

    @Test
    void codeGuessingIsStoppedAfterTenWrongCodesAnHour() throws Exception {
        String g = user("tguess");
        for (int i = 0; i < 10; i++) call(post("/api/v1/guardians/accept"), g, "{\"code\":\"WRONG" + (100 + i) + "\"}", 404);
        call(post("/api/v1/guardians/accept"), g, "{\"code\":\"WRONG999\"}", 429);
    }
}
