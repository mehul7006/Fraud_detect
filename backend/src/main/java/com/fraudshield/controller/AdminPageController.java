package com.fraudshield.controller;

import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;

/**
 * 20.8: the admin web dashboard (static files in resources/static/admin). The page itself holds no data and is public;
 * everything it shows comes from /api/v1/admin/** with the admin's JWT (ADMIN role, SecurityConfig).
 * login-config.json tells the page which sign-in it can offer: the dev email+password login (off in production) and/or
 * Firebase email+password (the public Firebase web API key; the page calls Google's Identity Toolkit, then
 * POST /api/v1/auth/firebase, exactly like the app).
 */
@Controller
public class AdminPageController {
    private final boolean passwordLogin;
    private final String firebaseApiKey;

    public AdminPageController(@Value("${fraudshield.auth.password-login:true}") boolean passwordLogin,
                               @Value("${fraudshield.firebase.web-api-key:}") String firebaseApiKey) {
        this.passwordLogin = passwordLogin;
        this.firebaseApiKey = firebaseApiKey == null ? "" : firebaseApiKey.trim();
    }

    @GetMapping("/admin")
    public String root() { return "redirect:/admin/"; }

    @GetMapping("/admin/")
    public String index() { return "forward:/admin/index.html"; }

    @GetMapping("/admin/login-config.json")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> loginConfig() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("passwordLogin", passwordLogin);
        m.put("firebaseApiKey", firebaseApiKey.isEmpty() ? null : firebaseApiKey);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(m);
    }
}
