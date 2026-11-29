package com.fraudshield;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import com.fraudshield.auth.FirebaseAuthTest;
import com.fraudshield.auth.FirebaseKeySource;
import com.fraudshield.repo.Repositories.UserRepository;
import java.security.PublicKey;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

/** Firebase sign-in: verified email required, same email = same account (verify on next login), hardened sign-up. */
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
@TestPropertySource(properties = "fraudshield.firebase.project-id=" + FirebaseAuthTest.PROJECT)
class FirebaseAuthIT {
    @Container @ServiceConnection
    static PostgreSQLContainer<?> pg = new PostgreSQLContainer<>("postgres:16");

    @TestConfiguration
    static class Keys {
        @Bean @Primary
        FirebaseKeySource testKeys() {
            return new FirebaseKeySource("http://unused") {
                @Override public PublicKey key(String kid) { return "k1".equals(kid) ? FirebaseAuthTest.KEY.getPublic() : null; }
            };
        }
    }

    @Autowired MockMvc mvc;
    @Autowired UserRepository users;

    /** tokens must be valid "now" for the real clock */
    static String idToken(String uid, String email, boolean verified) {
        long now = Instant.now().getEpochSecond();
        return FirebaseAuthTest.token(Map.of("sub", uid, "email", email, "email_verified", verified,
                "iat", now - 30, "exp", now + 3000, "auth_time", now - 60));
    }

    private org.springframework.test.web.servlet.ResultActions firebase(String token) throws Exception {
        return mvc.perform(post("/api/v1/auth/firebase").contentType(MediaType.APPLICATION_JSON).content("{\"idToken\":\"" + token + "\"}"));
    }

    private org.springframework.test.web.servlet.ResultActions register(String email, String password) throws Exception {
        return mvc.perform(post("/api/v1/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\":\"" + email + "\",\"password\":\"" + password + "\"}"));
    }

    @Test
    void verified_firebase_user_gets_tokens_and_an_account() throws Exception {
        String email = "g-" + UUID.randomUUID().toString().substring(0, 8) + "@example.com";
        firebase(idToken("uid-" + email, email, true)).andExpect(status().isOk()).andExpect(jsonPath("$.token").isNotEmpty());
        var u = users.findByEmail(email).orElseThrow();
        assertEquals("uid-" + email, u.getFirebaseUid());
        firebase(idToken("uid-" + email, email, true)).andExpect(status().isOk()); // second sign-in: same account
        assertEquals(1, users.findAll().stream().filter(x -> x.getEmail().equals(email)).count());
    }

    @Test
    void unverified_email_is_refused_and_creates_nothing() throws Exception {
        String email = "nv-" + UUID.randomUUID().toString().substring(0, 8) + "@example.com";
        firebase(idToken("uid-" + email, email, false)).andExpect(status().isForbidden());
        assertTrue(users.findByEmail(email).isEmpty());
    }

    @Test
    void existing_password_user_is_the_same_account_after_verified_sign_in() throws Exception {
        String email = "old-" + UUID.randomUUID().toString().substring(0, 8) + "@example.com";
        register(email, "Fraud-Shield-9").andExpect(status().isOk());
        Long id = users.findByEmail(email).orElseThrow().getId();
        firebase(idToken("uid-" + email, email.toUpperCase(), true)).andExpect(status().isOk());
        var u = users.findByEmail(email).orElseThrow();
        assertEquals(id, u.getId());
        assertEquals("uid-" + email, u.getFirebaseUid());
        // another Firebase account must not take over an email already linked to a different uid
        firebase(idToken("someone-else", email, true)).andExpect(status().isConflict());
    }

    @Test
    void forged_or_garbage_tokens_are_refused() throws Exception {
        String forged = FirebaseAuthTest.token(Map.of("sub", "x", "email", "x@example.com", "email_verified", true,
                "iat", Instant.now().getEpochSecond() - 10, "exp", Instant.now().getEpochSecond() + 3000,
                "auth_time", Instant.now().getEpochSecond() - 20), "k1", FirebaseAuthTest.OTHER.getPrivate());
        firebase(forged).andExpect(status().isUnauthorized());
        firebase("abc.def.ghi").andExpect(status().isUnauthorized());
    }

    @Test
    void sign_up_rules_on_the_password_endpoint() throws Exception {
        String ok = "r-" + UUID.randomUUID().toString().substring(0, 8) + "@example.com";
        register("a@test", "Fraud-Shield-9").andExpect(status().isBadRequest());
        register(ok, "password123").andExpect(status().isBadRequest());
        register(ok, "onlyletters").andExpect(status().isBadRequest());
        register(ok, "12345678").andExpect(status().isBadRequest());
        register(ok, "Fraud-Shield-9").andExpect(status().isOk());
    }
}
