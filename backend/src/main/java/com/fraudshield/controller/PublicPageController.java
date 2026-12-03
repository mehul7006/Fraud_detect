package com.fraudshield.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Google Play needs two PUBLIC pages: the privacy policy and how to delete the account. They are served by this server
 * on the API's own domain (no extra hosting). The HTML is generated from docs/PRIVACY-POLICY.md and
 * docs/ACCOUNT-DELETION.md by tools/release/build_public_pages.py; no data, no scripts.
 */
@Controller
public class PublicPageController {
    @GetMapping({"/privacy", "/privacy/"})
    public String privacy() { return "forward:/privacy/index.html"; }

    @GetMapping({"/delete-account", "/delete-account/"})
    public String deleteAccount() { return "forward:/delete-account/index.html"; }

    @GetMapping({"/terms", "/terms/"})
    public String terms() { return "forward:/terms/index.html"; }
}
