package com.fraudshield.controller;

import com.fraudshield.auth.CredentialRules;
import com.fraudshield.auth.FirebaseTokenVerifier;
import com.fraudshield.domain.User;
import com.fraudshield.dto.Dtos.AuthRequest;
import com.fraudshield.dto.Dtos.RefreshRequest;
import com.fraudshield.dto.Dtos.TokenResponse;
import com.fraudshield.repo.Repositories.UserRepository;
import com.fraudshield.security.TokenService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/v1/auth")
@io.swagger.v3.oas.annotations.security.SecurityRequirements   // public endpoints: no token needed
public class AuthController {
    public record FirebaseLoginRequest(@NotBlank @Size(max = 8192) String idToken) {}

    private final UserRepository users;
    private final PasswordEncoder encoder;
    private final TokenService tokens;
    private final FirebaseTokenVerifier firebase;
    private final boolean passwordLogin;

    public AuthController(UserRepository users, PasswordEncoder encoder, TokenService tokens, FirebaseTokenVerifier firebase,
                          @Value("${fraudshield.auth.password-login:true}") boolean passwordLogin) {
        this.users = users; this.encoder = encoder; this.tokens = tokens; this.firebase = firebase; this.passwordLogin = passwordLogin;
    }

    /**
     * Sign-in with a Firebase Authentication ID token (email + password with a verified email, or Google).
     * The email must be verified; an existing account with the same email is the same user ("verify on next login").
     */
    @PostMapping("/firebase")
    @Transactional
    public TokenResponse firebaseLogin(@Valid @RequestBody FirebaseLoginRequest r) {
        FirebaseTokenVerifier.FirebaseUser fu;
        try {
            fu = firebase.verify(r.idToken());
        } catch (FirebaseTokenVerifier.InvalidTokenException e) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Sign-in could not be verified - please sign in again");
        }
        if (fu.email() == null || fu.email().isBlank())
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "This sign-in has no email address");
        if (!fu.emailVerified())
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Please verify your email first - open the link we sent you");
        String email = fu.email().toLowerCase();
        User u = users.findByFirebaseUid(fu.uid()).orElse(null);
        if (u == null) {
            u = users.findByEmail(email).orElse(null);
            if (u != null && u.getFirebaseUid() != null && !u.getFirebaseUid().equals(fu.uid()))
                throw new ResponseStatusException(HttpStatus.CONFLICT, "This email is linked to another sign-in");
            if (u == null) u = new User(email, encoder.encode(UUID.randomUUID().toString())); // no usable password
            u.setFirebaseUid(fu.uid());
            u = users.save(u);
        }
        return tokens.login(u);
    }

    private void requirePasswordLogin() {
        if (!passwordLogin) throw new ResponseStatusException(HttpStatus.GONE, "Password sign-in is off - use the app's sign-in");
    }

    @PostMapping("/register")
    public TokenResponse register(@Valid @RequestBody AuthRequest r) {
        requirePasswordLogin();
        String bad = CredentialRules.emailProblem(r.email());
        if (bad == null) bad = CredentialRules.passwordProblem(r.password(), r.email());
        if (bad != null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, bad);
        String email = r.email().trim().toLowerCase();
        if (users.findByEmail(email).isPresent()) throw new ResponseStatusException(HttpStatus.CONFLICT, "Email already used");
        User u = users.save(new User(email, encoder.encode(r.password())));
        return tokens.login(u);
    }

    @PostMapping("/login")
    public TokenResponse login(@Valid @RequestBody AuthRequest r) {
        requirePasswordLogin();
        User u = users.findByEmail(r.email().trim().toLowerCase())
                .filter(x -> encoder.matches(r.password(), x.getPasswordHash()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid credentials"));
        return tokens.login(u);
    }

    /** 8.2: swap a refresh token (single use) for a new access + refresh token. */
    @PostMapping("/refresh")
    public TokenResponse refresh(@Valid @RequestBody RefreshRequest r) { return tokens.refresh(r.refreshToken()); }

    /** 8.2: log out - all refresh tokens revoked, every access token issued so far rejected (one phone at a time). */
    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(@org.springframework.security.core.annotation.AuthenticationPrincipal Long uid) {
        if (uid == null) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authentication required");
        tokens.logout(uid);
    }

    /** 8.2 / 7.11: an independent session for the background scanner, so it can renew itself while the app is closed. */
    /** Body: {"refreshToken": the app's current refresh token} - proof of a full login (security review 2026-12-03). */
    @PostMapping("/background-session")
    public TokenResponse backgroundSession(@org.springframework.security.core.annotation.AuthenticationPrincipal Long uid,
                                           @RequestBody(required = false) java.util.Map<String, String> body) {
        if (uid == null) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authentication required");
        return tokens.extraSession(uid, "background", body == null ? null : body.get("refreshToken"));
    }
}
