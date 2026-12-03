package com.fraudshield.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException;
import java.util.List;

@Configuration
public class SecurityConfig {

    @Bean
    PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder(); }

    @Bean
    SecurityFilterChain chain(HttpSecurity http, JwtService jwt,
                              com.fraudshield.repo.Repositories.UserRepository users,
                              @org.springframework.beans.factory.annotation.Value("${fraudshield.ratelimit.enabled:true}") boolean rlOn,
                              @org.springframework.beans.factory.annotation.Value("${fraudshield.ratelimit.per-minute:100}") long rlPerMin,
                              @org.springframework.beans.factory.annotation.Value("${fraudshield.ratelimit.auth-per-minute:10}") long rlAuthPerMin,
                              @org.springframework.beans.factory.annotation.Value("${fraudshield.cors.allowed-origins:}") List<String> corsOrigins)
            throws Exception {
        // 8.3: security headers on every response. The API returns JSON only, so the strictest CSP fits; the Swagger UI
        // pages (dev only, disabled in prod) need their scripts, so they are left out of the CSP.
        var notDocs = new org.springframework.security.web.util.matcher.NegatedRequestMatcher(
                new org.springframework.security.web.util.matcher.OrRequestMatcher(
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/swagger-ui/**"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/swagger-ui.html"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/v3/api-docs/**"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/admin"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/admin/**"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/privacy/**"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/delete-account/**"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/privacy"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/delete-account"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/terms"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/terms/**"),
                        new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/public.css")));
        // Play's public pages (privacy policy, account deletion): static text + one stylesheet from this server
        var publicPages = new org.springframework.security.web.util.matcher.OrRequestMatcher(
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/privacy"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/privacy/**"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/delete-account"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/delete-account/**"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/terms"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/terms/**"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/public.css"));
        // 20.8 admin dashboard: its own strict CSP - scripts / styles only from this server (no inline code), data only
        // from this server + Google's Identity Toolkit (Firebase email sign-in), no frames, no plugins
        var adminPages = new org.springframework.security.web.util.matcher.OrRequestMatcher(
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/admin"),
                new org.springframework.security.web.util.matcher.AntPathRequestMatcher("/admin/**"));
        http.headers(h -> h
                .contentTypeOptions(org.springframework.security.config.Customizer.withDefaults())
                .frameOptions(f -> f.deny())
                .referrerPolicy(r -> r.policy(org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter.ReferrerPolicy.NO_REFERRER))
                .httpStrictTransportSecurity(t -> t.includeSubDomains(true).maxAgeInSeconds(31_536_000)) // only on HTTPS
                .addHeaderWriter(new org.springframework.security.web.header.writers.StaticHeadersWriter(
                        "Permissions-Policy", "camera=(), microphone=(), geolocation=(), payment=(), usb=()"))
                .addHeaderWriter(new org.springframework.security.web.header.writers.DelegatingRequestMatcherHeaderWriter(notDocs,
                        new org.springframework.security.web.header.writers.StaticHeadersWriter(
                                "Content-Security-Policy", "default-src 'none'; frame-ancestors 'none'")))
                .addHeaderWriter(new org.springframework.security.web.header.writers.DelegatingRequestMatcherHeaderWriter(adminPages,
                        new org.springframework.security.web.header.writers.StaticHeadersWriter("Content-Security-Policy",
                                "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data:; "
                                + "connect-src 'self' https://identitytoolkit.googleapis.com; form-action 'self'; "
                                + "base-uri 'none'; frame-ancestors 'none'")))
                .addHeaderWriter(new org.springframework.security.web.header.writers.DelegatingRequestMatcherHeaderWriter(publicPages,
                        new org.springframework.security.web.header.writers.StaticHeadersWriter("Content-Security-Policy",
                                "default-src 'none'; style-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'"))));
        // 8.3: CORS closed unless web origins are named (the Android app sends no Origin, so it is unaffected)
        http.cors(c -> c.configurationSource(req -> {
            var cfg = new org.springframework.web.cors.CorsConfiguration();
            cfg.setAllowedOrigins(corsOrigins.stream().map(String::trim).filter(o -> !o.isEmpty()).toList());
            cfg.setAllowedMethods(List.of("GET", "POST", "DELETE"));
            cfg.setAllowedHeaders(List.of("Authorization", "Content-Type"));
            cfg.setExposedHeaders(List.of("X-Request-Id", "Retry-After"));
            cfg.setMaxAge(3600L);
            return cfg;
        }));
        http.csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(a -> a
                .requestMatchers(HttpMethod.POST, "/api/v1/auth/**").permitAll()
                .requestMatchers("/actuator/health", "/error").permitAll()
                .requestMatchers(HttpMethod.GET, "/v3/api-docs/**", "/swagger-ui/**", "/swagger-ui.html").permitAll()
                .requestMatchers("/api/v1/admin/**").hasRole("ADMIN")
                // 20.8: the admin PAGE (static HTML/JS/CSS + which sign-in to offer) holds no data - public; its data
                // comes from /api/v1/admin/** above
                .requestMatchers(HttpMethod.GET, "/admin", "/admin/", "/admin/index.html", "/admin/admin.js",
                        "/admin/admin.css", "/admin/login-config.json").permitAll()
                // Google Play: public privacy policy + account-deletion page (no data)
                .requestMatchers(HttpMethod.GET, "/privacy", "/privacy/", "/privacy/index.html", "/delete-account",
                        "/delete-account/", "/delete-account/index.html", "/terms", "/terms/", "/terms/index.html",
                        "/public.css").permitAll()
                .anyRequest().authenticated())
            .exceptionHandling(e -> e
                .authenticationEntryPoint((req, res, ex) -> com.fraudshield.error.ErrorBody.write(
                    res, org.springframework.http.HttpStatus.UNAUTHORIZED, "Authentication required", req.getRequestURI()))
                .accessDeniedHandler((req, res, ex) -> com.fraudshield.error.ErrorBody.write(
                    res, org.springframework.http.HttpStatus.FORBIDDEN, "Access denied", req.getRequestURI())))
            .addFilterBefore(new OncePerRequestFilter() {
                @Override
                protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
                        throws ServletException, IOException {
                    String h = req.getHeader("Authorization");
                    if (h != null && h.startsWith("Bearer ")) {
                        JwtService.Access acc = jwt.verify(h.substring(7));
                        // a validly signed token is not enough: the account must still exist (not deleted / DB reset)
                        // and the token must be newer than the user's last logout (8.2). Otherwise 401, never a 500.
                        var user = acc == null ? null : users.findById(acc.userId()).orElse(null);
                        boolean ok = user != null && (user.getTokensValidAfter() == null
                                || acc.issuedAt().isAfter(user.getTokensValidAfter()));
                        if (ok) {
                            Long uid = acc.userId();
                            // review 20.8: the role comes from the account NOW, not from the token - removing someone's
                            // ADMIN role takes effect at once instead of when their token expires
                            String role = user.getRole();
                            var authorities = "ADMIN".equals(role)
                                ? List.of(new org.springframework.security.core.authority.SimpleGrantedAuthority("ROLE_ADMIN"))
                                : List.<org.springframework.security.core.authority.SimpleGrantedAuthority>of();
                            SecurityContextHolder.getContext().setAuthentication(
                                new UsernamePasswordAuthenticationToken(uid, null, authorities));
                        }
                    }
                    chain.doFilter(req, res);
                }
            }, UsernamePasswordAuthenticationFilter.class)
            // 8.1: after the JWT filter, so limits are per user when logged in, per IP otherwise
            .addFilterAfter(new RateLimitFilter(rlOn, rlPerMin, rlAuthPerMin), UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
